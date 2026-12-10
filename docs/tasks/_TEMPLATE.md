# T-XXX Short title

Agent: claude | codex | any | Depends on: T-YYY (or none) | Phase: 0-5 (docs/ROADMAP.md) | Owns: `apps/windows/src/Island.Core/**`, `apps/windows/tests/Island.Core.Tests/**`
Subagents: none | which ones and why (see docs/AGENT_BOARD.md)

## Goal
One paragraph: what changes for the user, and why.

## Behaviour
- Bullet per rule. Precise enough that a test can be written from each bullet without reading the code.

## Acceptance
- One test per behaviour bullet (name them if you can).
- The command that proves it, e.g. `dotnet test apps/windows/Island.sln --filter "FullyQualifiedName~Island.Core.Tests"`
  or `cd apps/android && ./gradlew testDebugUnitTest --tests "app.island.core.*"`.
- Anything only a person with a device can check (overlay position, focus, OEM behaviour) is listed under
  "Manual verification" in RESULT.md as **unverified**, never as passed.

<!--
Add it to the board after this file is merged to main (agents read specs from main):
  bash -c 'source scripts/agents/common.sh; board add T-XXX --agent claude --title "..." --spec docs/tasks/T-XXX.md \
    --owns "apps/windows/src/Island.Core/**" "apps/windows/tests/Island.Core.Tests/**" \
    --accept "dotnet test apps/windows/Island.sln --filter FullyQualifiedName~Island.Core.Tests"'
Keep owns lists disjoint between tasks that should run in parallel. Shared contracts (shared/schemas, shared/test-vectors)
and solution/Gradle files get their own task first, because both clients depend on them.
Do not add tasks from a phase that the owner has not approved yet (HANDOFF.md says which phase is current).
-->
