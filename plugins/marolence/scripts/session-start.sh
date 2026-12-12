#!/usr/bin/env bash
# SessionStart hook of the Marolence plugin. It runs in every Claude Code
# session on the machine: outside a Marolence workspace it prints nothing and
# exits at once. Inside one it runs the workspace's own sync script (pushed to
# the orchestrator by Marolence) and passes its one-line report through.
# Portable to macOS, Linux and Windows Git Bash: no python3, no jq.

START="${CLAUDE_PROJECT_DIR:-$PWD}"
# Git Bash on Windows may hand over C:\... paths: turn them into /c/...
if command -v cygpath >/dev/null 2>&1; then
  START="$(cygpath -u "$START")"
fi

ROOT=""
dir="$START"
while :; do
  if [ -f "$dir/.marolence-workspace.json" ]; then
    ROOT="$dir"
    break
  fi
  parent="$(dirname "$dir")"
  { [ "$parent" = "$dir" ] || [ "$parent" = "." ]; } && break
  dir="$parent"
done
[ -z "$ROOT" ] && exit 0

ORCH=""
for candidate in "$ROOT"/*-marolence-client-orchestrator; do
  [ -d "$candidate" ] && ORCH="$candidate" && break
done
if [ -z "$ORCH" ]; then
  echo "This Marolence workspace ($ROOT) is incomplete: its client orchestrator folder is missing. Run /marolence:setup to finish it."
  exit 0
fi

bash "$ORCH/scripts/marolence-client-sync.sh" "$ROOT" --session-start

case "$START/" in
  "$ORCH"/*) ;;
  *) echo "This session started outside the project's home folder. Suggest restarting Claude Code from $ORCH: that folder has the project's context loaded (PROJECT.md, PRD) without scanning every repo." ;;
esac

exit 0
