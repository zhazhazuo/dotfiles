#!/usr/bin/env bash
#
# apply.test.sh — the three outcomes in pi/patches/apply.sh
#
# The failure this test pins: Apple's /usr/bin/patch answers its own
# "Unreversed (or previously applied) patch detected!" prompt with yes, so a
# reverse dry-run exits 0 on a file the patch has NOT touched. A check built on
# that exit status reports "already applied" for a file the patch cannot touch.
#
# The check must therefore judge by content, and it must separate a patch that
# is already applied from a patch whose context no longer matches. The second
# case hides a stale patch, and the third case is the one a pi update produces.
#
#   bash pi/patches/apply.test.sh
#
# Exit status 0 means every case passed.

set -euo pipefail

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
APPLY="$ROOT_DIR/apply.sh"
PATCH_FILE="$ROOT_DIR/pi-subagent-manager-hide-cost.patch"
NO_WAIT_PATCH="$ROOT_DIR/pi-subagent-manager-no-wait.patch"
PACKAGE="pi-subagent-manager"
TARGET="dist/ui/cost-footer.js"
INSTALLED_DIR="$HOME/.pi/agent/npm/node_modules/$PACKAGE"
INSTALLED="$INSTALLED_DIR/$TARGET"
MARKER="Local patch: the cost is not shown anywhere"
NO_WAIT_TARGETS=(
  dist/orch/prompt.js
  dist/orch/runtime.js
  dist/orch/tools.js
  dist/index.js
)

WORK=$(mktemp -d)
trap 'rm -rf -- "$WORK"' EXIT INT TERM

PASS=0
FAIL=0
ok() { PASS=$((PASS + 1)); printf 'ok   %s\n' "$1"; }
nope() { FAIL=$((FAIL + 1)); printf 'FAIL %s: %s\n' "$1" "$2"; }

if [[ ! -f "$INSTALLED" ]]; then
  printf 'skip: %s is not installed\n' "$PACKAGE"
  exit 0
fi

# The installed file carries the patch. Remove the three inserted lines to get
# the state an update leaves behind.
unpatched() {
  local out="$1"
  python3 - "$INSTALLED" "$out" <<'PY'
import sys

source, out = sys.argv[1], sys.argv[2]
lines = open(source).read().splitlines(keepends=True)
dropped = []
skip_next = False
for line in lines:
    stripped = line.strip()
    if stripped == "// Local patch: the cost is not shown anywhere, so nothing is published":
        skip_next = True
        continue
    if skip_next and stripped == "// and no footer item, status key or widget value is left behind.":
        continue
    if skip_next and stripped == "return;":
        skip_next = False
        continue
    skip_next = False
    dropped.append(line)
open(out, "w").write("".join(dropped))
PY
}

install_variant() { # path to the file body
  local source="$1" target
  mkdir -p "$WORK/packages/$PACKAGE/$(dirname "$TARGET")"
  cp "$source" "$WORK/packages/$PACKAGE/$TARGET"
  for target in "${NO_WAIT_TARGETS[@]}"; do
    mkdir -p "$WORK/packages/$PACKAGE/$(dirname "$target")"
    cp "$INSTALLED_DIR/$target" "$WORK/packages/$PACKAGE/$target"
  done
  (cd "$WORK/packages/$PACKAGE" && patch -R -p1 --silent <"$NO_WAIT_PATCH")
}

run_apply() {
  PI_NODE_MODULES_DIR="$WORK/packages" bash "$APPLY" 2>&1
}

# ── Case 1: a file the patch has not touched ────────────────────────────────
unpatched "$WORK/unpatched.js"
install_variant "$WORK/unpatched.js"
if output=$(run_apply); then
  if grep -q "applied to $PACKAGE" <<<"$output" \
    && grep -q "pi-subagent-manager-no-wait.patch: applied to $PACKAGE" <<<"$output" \
    && grep -qF "$MARKER" "$WORK/packages/$PACKAGE/$TARGET"; then
    ok "applies to an unpatched file and writes the change"
  else
    nope "applies to an unpatched file and writes the change" "output: $output"
  fi
else
  nope "applies to an unpatched file and writes the change" "exit non-zero: $output"
fi

# ── Case 2: the same file, a second time ────────────────────────────────────
if output=$(run_apply); then
  if grep -q "already applied" <<<"$output" \
    && grep -q "pi-subagent-manager-no-wait.patch: already applied" <<<"$output"; then
    ok "reports already applied on the second run"
  else
    nope "reports already applied on the second run" "output: $output"
  fi
else
  nope "reports already applied on the second run" "exit non-zero: $output"
fi

# ── Case 3: a no-wait target whose contents the patch does not match ───────
printf 'export const prompt = "updated";\n' >"$WORK/updated-prompt.js"
cp "$WORK/updated-prompt.js" "$WORK/packages/$PACKAGE/dist/orch/prompt.js"
if output=$(run_apply); then
  nope "reports a no-wait patch that does not apply" "exit was 0: $output"
else
  if grep -q "pi-subagent-manager-no-wait.patch: does not apply" <<<"$output"; then
    ok "reports a no-wait patch that does not apply, and exits non-zero"
  else
    nope "reports a no-wait patch that does not apply" "output: $output"
  fi
fi

# ── Case 4: a cost target whose contents the patch does not match ───────────
printf 'export function refresh(ctx) {\n  queueMicrotask(() => {});\n}\n' >"$WORK/updated.js"
install_variant "$WORK/updated.js"
if output=$(run_apply); then
  nope "reports a patch that does not apply" "exit was 0: $output"
else
  if grep -q "does not apply" <<<"$output"; then
    ok "reports a patch that does not apply, and exits non-zero"
  else
    nope "reports a patch that does not apply" "output: $output"
  fi
fi

printf '\n%s passed, %s failed\n' "$PASS" "$FAIL"
[[ "$FAIL" -eq 0 ]]