# Island — persistent project instructions

## Mission and stack
Build a reliable, lightweight, native Dynamic Island-style application for Windows and Android. Windows: C#/.NET 10/WPF/Win32/WinRT. Android: Kotlin/native Views overlay/Compose settings/coroutines/Flow. Local-first; no cloud for MVP. Shared JSON schemas, design tokens and contract test fixtures. Stack choices are provisional until Phase 0 validates them.

## Read before work
Read `HANDOFF.md`, `docs/PLAN.md`, `docs/ARCHITECTURE.md` and `docs/ROADMAP.md`. Read relevant design, contracts, performance, testing and security docs when working in those areas. Respect ADRs. Do not expand scope without recording justification and obtaining approval where a phase gate or sensitive action is involved.

## Non-negotiable engineering rules
- Core logic independent of OS/UI; typed events, pure reducer, bounded event handling, validated action dispatcher.
- No unnecessary polling, idle rendering, UI-thread blocking, unbounded queues/caches or leaked subscriptions.
- No root/admin, protected screen bypass, accessibility workaround, credential imitation, sensitive logs or cloud dependency for MVP.
- Use native API availability and permission checks; degrade gracefully. Test permission revocation and lifecycle recovery.
- Native accessible controls and interruptible motion, reduced-motion support, safe hit-testing and no focus theft.
- Add dependencies/languages only with documented justification; pin toolchain after feasibility.
- Do not install third-party skills, change security settings, publish, push, sign, or deploy without explicit user approval. Never read or expose secrets.

## Work procedure
1. Inspect actual repository, toolchain and applicable skills. Do not assume installed tools.
2. Write a small scoped plan and acceptance criteria before editing.
3. Delegate to specialist agents where useful; separate file ownership and independent review.
4. Implement smallest complete vertical slice and tests; run affected builds and tests.
5. Run relevant security/performance/UX review; fix confirmed blockers.
6. Update documentation/ADR and `HANDOFF.md` with changed files, command results, limitations and next task.

## Definition of done
Feature compiles, relevant tests actually pass, acceptance criteria verified, denied permissions/recovery handled, performance budget measured where relevant, no unresolved critical/high release blockers, docs updated. If device/build access is missing, label unverified; never fabricate logs, tests, benchmarks or compatibility claims. Do not silently treat a blocked test as passing.

## Continuity
Before compaction or handoff, preserve decisions, changed files, failures, evidence, open risks and next actionable step. Keep context focused; use specialized skills instead of bloating this file. Phase 0 is the current gate; no full implementation until feasibility is evaluated and the owner approves the next phase.
