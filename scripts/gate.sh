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
# Which checks run depends on what the branch changed: each solution under apps/windows is built and tested with dotnet,
# each Gradle project under apps/android with Gradle, and shared/ changes run all of them. Projects that do not exist
# yet are reported and skipped, never counted as tested.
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
WIN_DIR=${WIN_DIR:-apps/windows}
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

# What to run. Every solution under apps/windows (*.sln) and every Gradle project under apps/android (a directory with
# gradlew) is a unit: spikes each have their own. A unit runs when the branch touched its folder, or when --main or a
# shared/ change asks for everything.
ALL=0
{ [[ $MODE == main ]] || grep -qE '^(shared/|scripts/gate\.sh)' <<< "$CHANGED"; } && ALL=1
touched() {  # does the branch change anything under directory $1? Literal prefix match, no regex.
  (( ALL )) && return 0
  local f; while IFS= read -r f; do [[ $f == "$1"/* ]] && return 0; done <<< "$CHANGED"
  return 1
}

ran=0
# No depth limit, so a nested project can never be skipped silently; build output folders are pruned.
SLNS=$(find "$WIN_DIR" -name '*.sln' -not -path '*/node_modules/*' -not -path '*/bin/*' -not -path '*/obj/*' 2>/dev/null | sort)
GRADLE_DIRS=$(find "$ANDROID_DIR" -name gradlew -not -path '*/build/*' -not -path '*/.gradle/*' -exec dirname {} \; 2>/dev/null | sort)
echo "gate: mode=$MODE branch=$BRANCH base=${BASE:0:9} changed=$(grep -c . <<< "$CHANGED") all=$ALL solutions=$(grep -c . <<< "$SLNS") gradle=$(grep -c . <<< "$GRADLE_DIRS")"

while IFS= read -r sln; do
  [[ -z $sln ]] && continue
  touched "$(dirname "$sln")" || continue
  command -v dotnet >/dev/null || fail "dotnet is not installed or not on PATH, but $sln needs it (see docs/phase0/environment.md)"
  dotnet build "$sln" -c "$VARIANT" --nologo || fail "dotnet build $sln"
  dotnet test "$sln" -c "$VARIANT" --no-build --nologo || fail "dotnet test $sln"
  ran=1
done <<< "$SLNS"

while IFS= read -r dir; do
  [[ -z $dir ]] && continue
  touched "$dir" || continue
  case $MODE in
    fast) TASKS=("test${VARIANT}UnitTest" "lint${VARIANT}") ;;
    *)    TASKS=("assemble${VARIANT}" "test${VARIANT}UnitTest" "lint${VARIANT}") ;;
  esac
  ( cd "$dir" && G=./gradlew && { [[ -x $G ]] || G="sh ./gradlew"; } && $G "${TASKS[@]}" --continue --console=plain ) \
    || fail "gradle ${TASKS[*]} in $dir"
  ran=1
done <<< "$GRADLE_DIRS"

if (( ! ran )); then
  if (( ALL )) || grep -qE '^apps/' <<< "$CHANGED"; then
    echo "GATE NOTE: nothing under apps/ was built or tested (no solution or Gradle project covers the changed paths yet)"
  fi
fi
(( ran )) || echo "GATE NOTE: no project was built or tested. Only the policy checks ran."
echo "GATE PASS"
