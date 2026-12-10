#!/usr/bin/env bash
# gate.sh - the single definition of "this change is acceptable".
# The merge bot and CI always run the copy on origin/main, so a branch cannot weaken its own referee.
# Agents run it with --fast as a self-check before handing off.
#
#   bash scripts/gate.sh --fast [--owns .agent/owns.txt]           agent self-check
#   bash scripts/gate.sh --full --branch B --owns F                merge bot / CI
#   bash scripts/gate.sh --main                                    verify main itself
#
# Exit: 0 pass | 1 build/test failure (agent can fix) | 2 policy violation (a human decides)
#
# Which checks run depends on what the branch changed (apps/windows -> dotnet, apps/android -> Gradle,
# shared/ -> both). Projects that do not exist yet (Phase 0) are reported and skipped, never counted as tested.
# Device behaviour (overlay, focus, OEM quirks) cannot be gated here: it needs a person and a device (docs/TEST_PLAN.md).
set -uo pipefail

MODE=full; BRANCH=$(git rev-parse --abbrev-ref HEAD); OWNS=""
while (($#)); do
  case $1 in
    --fast) MODE=fast ;; --full) MODE=full ;; --main) MODE=main ;;
    --branch) BRANCH=$2; shift ;;
    --owns) OWNS=$2; shift ;;
    *) echo "gate: unknown argument $1"; exit 2 ;;
  esac
  shift
done

# ---- project knobs: edit these on main (agents cannot) -------------------------------------
# Local toolchain paths. Read from origin/main, never from the branch under test, so a branch cannot run its own
# shell code here (the gate itself is also always main's copy). No-op in CI: the paths don't exist.
_env=$(git show origin/main:scripts/agents/env.sh 2>/dev/null) && eval "$_env"
WIN_SLN=${WIN_SLN:-apps/windows/Island.sln}
ANDROID_DIR=${ANDROID_DIR:-apps/android}
VARIANT=${VARIANT:-Debug}
MAX_LINES=${MAX_LINES:-800}                      # bigger agent diffs must be split
PROTECTED='^(scripts/gate\.sh|scripts/agents/|\.github/|\.githooks/|\.claude/|(.*/)?(AGENTS|CLAUDE)\.md$|apps/android/gradle/wrapper/)'
# ---------------------------------------------------------------------------------------------

fail()   { echo "GATE FAIL: $*"; exit 1; }
policy() { echo "POLICY: $*"; exit 2; }

BASE=$(git merge-base HEAD origin/main) || policy "no merge-base with origin/main (run git fetch)"
CHANGED=$(git diff --name-only "$BASE" HEAD)

if [[ $MODE != main && $BRANCH == agent/* ]]; then
  hits=$(grep -E "$PROTECTED" <<< "$CHANGED") && policy "agent branch changes protected files: $(echo $hits)"
  hits=$(git diff --diff-filter=D --name-only "$BASE" HEAD | grep -E '/tests?/|/src/(test|androidTest)/|Tests?\.(cs|kt)$') \
    && policy "agent branch deletes test files: $(echo $hits)"
  hits=$(git diff -U0 "$BASE" HEAD -- '*Tests*' '*/test/*' '*/androidTest/*' | grep -E '^\+.*(@(Ignore|Disabled)\b|Skip *=|\[Ignore\])') \
    && policy "agent branch skips or ignores tests: $hits"
  lines=$(git diff --numstat "$BASE" HEAD | awk '{a += $1; d += $2} END {print a + d + 0}')
  (( lines <= MAX_LINES )) || policy "diff is $lines lines (> $MAX_LINES); split the task"
  if [[ -n $OWNS ]]; then
    mapfile -t pats < <(tr -d '\r' < "$OWNS")
    bad=""
    while IFS= read -r f; do
      [[ -z $f ]] && continue
      ok=0
      for p in "${pats[@]}"; do [[ -n $p && $f == $p ]] && { ok=1; break; }; done   # unquoted $p = glob; * spans /
      (( ok )) || bad+="$f "
    done <<< "$CHANGED"
    [[ -z $bad ]] || policy "files outside the task's owns list: $bad"
  fi
fi

# What to run. main mode and shared/ changes run everything that exists; otherwise only what the branch touched.
RUN_WIN=0; RUN_AND=0
if [[ $MODE == main ]] || grep -qE '^(shared/|scripts/gate\.sh)' <<< "$CHANGED"; then RUN_WIN=1; RUN_AND=1; fi
grep -qE '^apps/windows/' <<< "$CHANGED" && RUN_WIN=1
grep -qE '^apps/android/' <<< "$CHANGED" && RUN_AND=1

ran=0
echo "gate: mode=$MODE branch=$BRANCH base=${BASE:0:9} changed=$(grep -c . <<< "$CHANGED") windows=$RUN_WIN android=$RUN_AND"

if (( RUN_WIN )); then
  if [[ ! -f $WIN_SLN ]]; then
    echo "GATE NOTE: $WIN_SLN does not exist yet: Windows build/tests NOT run"
  elif ! command -v dotnet >/dev/null; then
    fail "dotnet is not installed or not on PATH, but $WIN_SLN needs it (see HANDOFF.md)"
  else
    dotnet build "$WIN_SLN" -c "$VARIANT" --nologo || fail "dotnet build $WIN_SLN"
    dotnet test "$WIN_SLN" -c "$VARIANT" --no-build --nologo || fail "dotnet test $WIN_SLN"
    ran=1
  fi
fi

if (( RUN_AND )); then
  G=./gradlew
  if [[ ! -f $ANDROID_DIR/gradlew ]]; then
    echo "GATE NOTE: $ANDROID_DIR/gradlew does not exist yet: Android build/tests NOT run"
  else
    case $MODE in
      fast) TASKS=("test${VARIANT}UnitTest" "lint${VARIANT}") ;;
      *)    TASKS=("assemble${VARIANT}" "test${VARIANT}UnitTest" "lint${VARIANT}") ;;
    esac
    ( cd "$ANDROID_DIR" && { [[ -x $G ]] || G="sh ./gradlew"; } && $G "${TASKS[@]}" --continue --console=plain ) \
      || fail "gradle ${TASKS[*]} in $ANDROID_DIR"
    ran=1
  fi
fi

(( ran )) || echo "GATE NOTE: no project was built or tested (nothing changed that has a build yet). Only the policy checks ran."
echo "GATE PASS"
