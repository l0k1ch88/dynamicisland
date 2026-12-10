# Phase 0 — feasibility: shared rules and requirement IDs

Every Phase 0 task (T-001 to T-015 in `docs/tasks/`) follows these rules. The goal of Phase 0 is **evidence**, not product
code: spikes are small, independently buildable prototypes under `apps/*/spikes/`. They are not the Phase 1 foundation and
must not be copied into it without a task.

## Rules for every Phase 0 task
- **Evidence labels.** Every claim in a doc is one of: `verified` (you ran it, command and result recorded), `failed`,
  `blocked` (cannot run here, say why), or `unverified` (reasoned or from documentation only). Never write `verified` for
  something you did not run. A generated test that was not executed is not evidence.
- **No fabricated numbers.** Benchmarks, versions and device results come from real command output, pasted verbatim
  (trimmed) into the evidence doc with the command, date and machine. If a tool or device is missing, write `blocked`.
- **No installs or system changes.** Do not install SDKs, tools, skills or packages, change PATH, enable developer mode,
  change security settings, sign, publish or push. If something is missing, record what is missing and write
  `STATUS: blocked` only if the whole task depends on it. Restoring NuGet/Gradle dependencies a project already declares
  is allowed; adding a new dependency needs a one-line justification in the task's evidence doc.
- **Scope.** C#/.NET/WPF/Win32 on Windows, Kotlin/Views on Android. No cloud, Flutter, Electron, MAUI, React Native, or
  unrelated widgets. No root/admin, accessibility-service workaround, or protected-surface bypass.
- **Testable core.** Put logic that can be pure (geometry, easing, placement, mapping to `shared/schemas/event.schema.json`)
  in classes with no OS/UI types, and unit-test it (xUnit / JUnit). Device or window behaviour that cannot be unit-tested is
  listed under "Manual verification" in `RESULT.md` and in `docs/phase0/manual-test-steps.md` as `unverified`.
- **Evidence docs** live in `docs/phase0/evidence/<topic>.md` with: what was built, exact commands + exit codes + results,
  limitations, and the matrix IDs it covers. Update the status of those IDs only in the final report task (T-015).
- Respect `CLAUDE.md`: scope, security rules, and definition of done. The owner approves the Phase 0 gate; no task starts
  Phase 1 work.

## Requirement IDs (used by the matrix and every task)
Windows
- `W-OVL-1` borderless, transparent, topmost WPF overlay
- `W-OVL-2` interactive geometry; input outside it reaches the window below
- `W-OVL-3` no activation or focus theft
- `W-ANI-1` smooth, interruptible compact-to-expanded motion; reduced-motion honoured
- `W-DPI-1` multi-monitor and per-monitor DPI awareness
- `W-MED-1` system media session access (metadata, controls, session add/remove)
- `W-NOT-1` notification access and packaging identity
- `W-WPF-1` WPF transparency rendering constraints and fallback
- `W-PERF-1` idle CPU / working set baseline

Android
- `A-OVL-1` user-authorized overlay window (`TYPE_APPLICATION_OVERLAY`)
- `A-SVC-1` compliant service lifecycle and foreground-service type
- `A-PLC-1` configurable cutout placement and below-status-bar fallback
- `A-ANI-1` smooth, interruptible transitions; animator-scale / reduced-motion honoured
- `A-MED-1` media session access
- `A-PERM-1` permission denial and revocation handling
- `A-LIFE-1` screen-off and process-death recovery
- `A-API-1` supported API levels and foreground-service policy verified against current docs
- `A-PERF-1` PSS / battery baseline

Shared
- `S-CON-1` event schema + fixture can be consumed identically in C# and Kotlin
