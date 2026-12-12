#!/usr/bin/env bash
# Fixture test of plugins/marolence/scripts/session-start.sh with a stub sync script.
set -u

HOOK="$(cd "$(dirname "$0")/.." && pwd)/plugins/marolence/scripts/session-start.sh"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

SYNC_LINE="STUB SYNC OK"
FAILED=0

# A complete workspace: root marker, orchestrator with a stub sync script, one product repo.
WS="$TMP/acme-workspace"
ORCH="$WS/acme-marolence-client-orchestrator"
mkdir -p "$ORCH/scripts" "$WS/acme-api/src"
echo '{}' > "$WS/.marolence-workspace.json"
cat > "$ORCH/scripts/marolence-client-sync.sh" <<STUB
#!/usr/bin/env bash
[ "\$1" = "$WS" ] && [ "\$2" = "--session-start" ] && echo "$SYNC_LINE" || echo "STUB GOT WRONG ARGS: \$*"
STUB

# A workspace whose orchestrator is missing.
BROKEN="$TMP/broken-workspace"
mkdir -p "$BROKEN/acme-api"
echo '{}' > "$BROKEN/.marolence-workspace.json"

OUTSIDE="$TMP/somewhere-else"
mkdir -p "$OUTSIDE"

RESTART="This session started outside the project's home folder. Suggest restarting Claude Code from $ORCH: that folder has the project's context loaded (PROJECT.md, PRD) without scanning every repo."
SETUP="This Marolence workspace ($BROKEN) is incomplete: its client orchestrator folder is missing. Run /marolence:setup to finish it."

check() {
  local name="$1" dir="$2" expected="$3" out code
  out="$(CLAUDE_PROJECT_DIR="$dir" bash "$HOOK" 2>&1)"
  code=$?
  if [ "$code" -ne 0 ] || [ "$out" != "$expected" ]; then
    echo "FAIL $name (exit $code)"
    echo "  expected: $(printf '%q' "$expected")"
    echo "  got:      $(printf '%q' "$out")"
    FAILED=1
  else
    echo "ok   $name"
  fi
}

check "outside a workspace: no output" "$OUTSIDE" ""
check "in the orchestrator: sync line only" "$ORCH" "$SYNC_LINE"
check "inside the orchestrator: sync line only" "$ORCH/scripts" "$SYNC_LINE"
check "at the workspace root: sync + restart" "$WS" "$SYNC_LINE
$RESTART"
check "in a product repo: sync + restart" "$WS/acme-api/src" "$SYNC_LINE
$RESTART"
check "orchestrator missing: setup line" "$BROKEN/acme-api" "$SETUP"

# With no CLAUDE_PROJECT_DIR the hook starts from the working directory.
out="$(cd "$ORCH" && env -u CLAUDE_PROJECT_DIR bash "$HOOK" 2>&1)"
if [ "$out" = "$SYNC_LINE" ]; then echo "ok   falls back to PWD"; else echo "FAIL falls back to PWD: $(printf '%q' "$out")"; FAILED=1; fi

exit $FAILED
