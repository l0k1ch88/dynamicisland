# Project Island
Native Dynamic Island-style overlays for Windows and Android. Planning and Claude Code starter repository, not an implemented application.

## Start here
1. Extract this archive into a new project directory; initialize Git if needed.
2. Read `docs/PLAN.md`, `docs/ARCHITECTURE.md` and `docs/ROADMAP.md`.
3. Review `.claude/settings.json` and any locally installed third-party skills before granting trust.
4. Open Claude Code in the repository root (`claude`). Paste `PROMPT.md` to start Phase 0.
5. Record evidence and open issues in `HANDOFF.md`. Do not proceed beyond the feasibility gate without a decision.

## Repository map
```text
island/
  README.md  CLAUDE.md  PROMPT.md  HANDOFF.md
  docs/     PLAN.md  ARCHITECTURE.md  DESIGN_SYSTEM.md  ROADMAP.md
            API_CONTRACT.md  TEST_PLAN.md  THREAT_MODEL.md  PERFORMANCE.md
            AI_WORKFLOW.md  adr/
  apps/     windows/  android/
  shared/   schemas/  design-tokens/  test-vectors/  assets/  localization/
  services/ relay/ (deferred)
  scripts/  build/  test/  benchmark/  release/
  .claude/  settings.json  agents/  skills/  rules/
  .github/  workflows/ (deferred until SDK validation)
```

## Status
Phase 0 not started. No application source, native SDKs, tests or benchmarks have been executed. All targets are proposals. No third-party skills have been installed by this package. No secrets, account credentials or signing keys are included.
