#!/usr/bin/env bash
#
# Release a Home Assistant configuration that lives in git.
# Run it on the Home Assistant machine, in the config folder (for example from the SSH add-on):
#
#   1. commit what Home Assistant wrote itself (UI changes) as "updates from Home Assistant"
#   2. git pull --rebase, then git push
#   3. look at what came in and decide: nothing, reload or restart
#   4. config check before every reload or restart
#   5. reload all YAML, or restart Home Assistant Core
#
# It stops at the first error and never leaves a half-finished rebase behind.
#
# Usage: ./scripts/release.sh [--restart | --reload | --no-restart]
#   no option     decide automatically (see decide_action below)
#   --restart     always restart
#   --reload      always check and reload, never restart
#   --no-restart  only sync: no check, reload or restart
#
# Needs: git, the `ha` CLI and SUPERVISOR_TOKEN (all present in the SSH add-on on
# Home Assistant OS). Part of https://github.com/CZYK-Solutions/home-assistant-playbook (MIT).

set -euo pipefail

LOCAL_COMMIT_MESSAGE="updates from Home Assistant"
STATE_DIR="${STATE_DIR:-/config/release_state}"

# Top-level keys in packages that homeassistant.reload_all reloads. Anything else
# (sensor:, shell_command:, utility_meter:, mqtt:, ...) needs a restart.
RELOADABLE_KEYS="template automation script scene group timer counter schedule command_line rest homeassistant input_boolean input_button input_datetime input_number input_select input_text"

# Started from a UI button (ssh into the add-on), SUPERVISOR_TOKEN can be missing. Take it from
# the add-on's environment, the way an interactive login does.
if [[ -z "${SUPERVISOR_TOKEN:-}" && -r /run/s6/container_environment/SUPERVISOR_TOKEN ]]; then
  SUPERVISOR_TOKEN="$(cat /run/s6/container_environment/SUPERVISOR_TOKEN)"
  export SUPERVISOR_TOKEN
fi

echo "🕒 Release started: $(date '+%Y-%m-%d %H:%M:%S %Z') ($*)"
trap 'rc=$?; echo ""; echo "🕒 Release finished: $(date "+%Y-%m-%d %H:%M:%S %Z") (exit $rc)"' EXIT

# Always run from the repository root, also when started from scripts/.
cd "$(dirname "${BASH_SOURCE[0]}")/.."

MODE=auto
for arg in "$@"; do
  case "$arg" in
    --no-restart) MODE=none ;;
    --reload) MODE=reload ;;
    --restart) MODE=restart ;;
    *)
      echo "Unknown option: $arg"
      echo "Usage: $0 [--restart | --reload | --no-restart]"
      exit 1
      ;;
  esac
done

# Files from the commits that came in (r0..HEAD), without our own local commits: those are live already.
incoming_files() {
  git log --no-merges --format= --name-only --invert-grep \
    --grep="^${LOCAL_COMMIT_MESSAGE}\$" "$1..HEAD" | sed '/^$/d' | sort -u || true
}

# Sets ACTION (none|reload|restart) and REASON for what came in. When in doubt: restart.
decide_action() {
  local r0="$1" files f key keys
  ACTION=none
  REASON="nothing from outside Home Assistant"
  files="$(incoming_files "$r0")"
  [[ -n "$files" ]] || return 0
  REASON="only docs, scripts or YAML dashboards"
  while IFS= read -r f; do
    case "$f" in
      *.md|docs/*|scripts/*|www/*|dashboards/*.yaml|.gitignore)
        ;;
      automations.yaml|scripts.yaml|scenes.yaml|custom_templates/*)
        if [[ $ACTION == none ]]; then ACTION=reload; REASON="$f"; fi
        ;;
      packages/*.yaml)
        # Old and new version both count: removing a sensor: block needs a restart too.
        keys="$( { git show "$r0:$f" 2>/dev/null || true; git show "HEAD:$f" 2>/dev/null || true; } \
                 | grep -oE '^[a-z_]+:' | tr -d ':' | sort -u)" || true
        for key in $keys; do
          if [[ " $RELOADABLE_KEYS " != *" $key "* ]]; then
            ACTION=restart; REASON="$f has '$key:' (not reloadable)"; return 0
          fi
        done
        if [[ $ACTION == none ]]; then ACTION=reload; REASON="$f"; fi
        ;;
      *)
        ACTION=restart; REASON="$f"; return 0
        ;;
    esac
  done <<< "$files"
}

# Reload through the Supervisor proxy to the Core API. Returns 1 if the API does not answer.
reload_all() {
  local svc code
  for svc in homeassistant/reload_all homeassistant/reload_custom_templates; do
    code="$(curl -s -o /dev/null -w '%{http_code}' -X POST \
      -H "Authorization: Bearer ${SUPERVISOR_TOKEN:-}" -H "Content-Type: application/json" \
      -d '{}' "http://supervisor/core/api/services/$svc")" || code=000
    echo "   $svc -> HTTP $code"
    [[ "$code" == 200 ]] || return 1
  done
}

# Remote state before the sync: everything after it that is not ours came in.
R0="$(git rev-parse '@{u}' 2>/dev/null || git rev-parse HEAD)"

echo "📝 Committing changes made in Home Assistant..."
if [[ -n "$(git status --porcelain)" ]]; then
  git status --short
  git add -A
  git commit -m "$LOCAL_COMMIT_MESSAGE"
else
  echo "No local changes."
fi

echo ""
echo "🔄 Pulling and rebasing..."
if ! git pull --rebase; then
  echo ""
  echo "❌ Rebase failed. Aborting it, so the repository is not left half-rebased."
  git rebase --abort >/dev/null 2>&1 || true
  echo "Resolve the conflict and run again. Nothing was pushed, checked or restarted."
  exit 1
fi

echo ""
echo "🚀 Pushing..."
git push

# Last successful sync, for a sensor in Home Assistant (keep STATE_DIR out of git).
mkdir -p "$STATE_DIR" && date -Iseconds > "$STATE_DIR/last_sync" || true

echo ""
if [[ $MODE == auto ]]; then
  decide_action "$R0"
  echo "🧭 Decided: $ACTION ($REASON)"
  incoming_files "$R0" | sed 's/^/   /'
else
  ACTION=$MODE
  echo "🧭 Chosen by option: $ACTION"
fi

if [[ $ACTION == none ]]; then
  echo "⏭️ No check, reload or restart needed."
  exit 0
fi

echo ""
echo "🔍 Checking the configuration..."
if ! ha core check; then
  echo ""
  echo "❌ Config check failed. Nothing reloaded or restarted."
  exit 1
fi

if [[ $ACTION == reload ]]; then
  echo ""
  echo "♻️ Reloading YAML..."
  if reload_all; then
    echo ""
    echo "✅ Release complete (reload)."
    exit 0
  fi
  echo "⚠️ Reload through the API failed; restarting instead."
fi

date -Iseconds > "$STATE_DIR/last_restart" || true
echo ""
echo "🔄 Restarting Home Assistant Core..."
ha core restart

echo ""
echo "✅ Release complete (restart)."
