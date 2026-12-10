# Agent task board

A local board where coding agents (Claude Code, Codex) **claim** tasks, work them in their own git worktree, and hand
them off for a pull request. A web dashboard shows who holds what. Ported from the Verse Cards (GeniusApp) project and
adapted to Island's two stacks (C#/.NET/WPF and Kotlin/Android). Python 3.9+ and Git Bash (Windows) are the only
requirements; everything is stdlib and offline.

## How it works
```
docs/tasks/T-NNN.md  --board add-->  tasks.json (in <git-dir>/agent-board, never committed)
agent-loop.sh (one per agent worktree):  claim -> work on agent/<kind>/T-NNN -> gate -> ready
merge-bot.sh  (the "PR watcher"):        ready -> rebase + gate -> push branch -> open PR -> sync PR state
dashboard.py  (localhost:8765):          see, assign and start tasks
```
Lifecycle: `todo -> claimed -> ready -> verifying -> pr_open -> merged`. Rework (capped at 3 attempts), `paused`
(usage limit) and `needs_human` (conflict, policy violation, expired lease) are side exits. A task also has an `owns`
list of globs; two tasks whose `owns` overlap never run at the same time, and a task waits until its `deps` are merged.
Claiming is atomic (a mkdir mutex plus atomic file replace), so two agents can never take the same task.

## One-time setup
1. The folder must be a git repo with an `origin` and a pushed `main` (`git init`, add the remote, push the planning kit).
2. Fill in `scripts/agents/env.sh` with this machine's SDK paths once Phase 0 has chosen them.
3. From the main checkout, in Git Bash: `bash scripts/agents/setup.sh claude-1 codex-1`
   (creates worktrees `bot`, `claude-1`, `codex-1` next to the repo and installs the scripts into the board directory).
   Re-run it after you change anything in `scripts/agents/`.
4. `python scripts/agents/dashboard.py` and open http://127.0.0.1:8765/
5. Write a spec from `docs/tasks/_TEMPLATE.md` (`docs/tasks/T-NNN.md`) and merge it to `main`: agents read specs from
   `main`. Its header lines (Agent, Depends on, Prio, Owns, Accept) are the board entry, so add it with
   `python scripts/agents/seed-tasks.py docs/tasks/T-NNN.md` (several files at once are fine, `--dry-run` previews,
   tasks already on the board are skipped). Check with `bash -c 'source scripts/agents/common.sh; board list'`.
   Phase 0 is already split into T-001 to T-016: see `docs/phase0/README.md` for the rules and requirement IDs.

Use **Start now** on a task in the dashboard to run an agent loop for just that task, or start loops yourself:
`bash "$(git rev-parse --git-common-dir)/agent-board/bin/agent-loop.sh" claude-1 claude`.

## Rules that matter
- **Nothing is pushed or merged without you.** Agents never run `git push`, `gh` or the board. The PR watcher is off
  until you enable it on the dashboard (it asks for confirmation first); it pushes only `agent/*` branches, opens
  PRs, and never merges or touches `main`. `.githooks/pre-push` blocks direct pushes to `main`.
- **Phase gates stay yours.** Only add tasks for the phase that `HANDOFF.md` says is current.
- `scripts/gate.sh` is the referee and always runs from `origin/main`. It rejects agent branches that edit protected
  files (`scripts/`, `.github/`, `.githooks/`, `.claude/`, `CLAUDE.md`), delete or skip tests, touch files outside
  `owns`, or exceed 800 changed lines. It builds and tests every solution under `apps/windows` (`dotnet`) and every Gradle project under
  `apps/android` that the branch touched (all of them for `--main` or a `shared/` change) and prints `GATE NOTE` for anything it had to skip. A skipped check is not a pass.
- The gate cannot verify overlay behaviour on a device. Agents list those items as **unverified** in `RESULT.md`
  and a person checks them (see `docs/TEST_PLAN.md`).
- Subscription auth only: the scripts unset `ANTHROPIC_API_KEY` / `OPENAI_API_KEY` so the CLIs do not bill an API key.

## Agent task protocol
1. Read `.agent/TASK.json` and the spec it names. If the task has notes, the newest one says why the last attempt was
   sent back: fix that first.
2. Read `CLAUDE.md`, `HANDOFF.md` and the docs the spec points to. Follow existing patterns.
3. Change only files matching `.agent/owns.txt`. If the task cannot be done without another path, stop and write
   `STATUS: blocked` naming the file and the change needed.
4. Write or update a test for every acceptance bullet. Never delete, skip or `@Ignore` tests.
5. Iterate with narrow commands (a single test class or project); finish with `bash scripts/gate.sh --fast --owns .agent/owns.txt`.
6. Do not commit, push, switch branches or run `gh`: the runner commits and the PR watcher integrates.
7. Keep `.agent/PROGRESS` current (two lines: `done: <0-100>` and `left: <text>`); the dashboard shows it.
8. Finish with `.agent/RESULT.md`:
   ```
   STATUS: done            <- or: STATUS: blocked
   ## Changes             files and what changed, one line each
   ## Tests               tests added/changed and what behaviour each covers
   ## Verification        each command run and its real result (pass/fail, counts); label anything not run
   ## Manual verification what a person must check on a device; mark it unverified
   ## For the reviewer    risks, assumptions, anything you were unsure about
   ```
   Never report a check as passed that you did not run.

## Commands
| Purpose | Command |
|---|---|
| Self-check before hand-off (required) | `bash scripts/gate.sh --fast --owns .agent/owns.txt` |
| Windows build / tests | `dotnet build apps/windows/Island.sln` / `dotnet test apps/windows/Island.sln` |
| Android unit tests / lint | `cd apps/android && ./gradlew testDebugUnitTest lintDebug` |
| Board status | `bash -c 'source scripts/agents/common.sh; board list'` |
| Stop everything (circuit breaker) | create the `STOP` file in the board directory; delete it to resume |

The Windows and Android commands are provisional until Phase 0 creates the projects and pins the toolchain.
