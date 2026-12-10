# Roadmap and acceptance gates
Planning envelope: nine weeks, provisional and dependent on actual time and feasibility. P0 is a standalone MVP; P1/P2/P3 are subsequent releases. Checkboxes represent work not yet completed.

## Phase 0 — Feasibility (week 1)
- [ ] Inspect installed SDKs, Windows build tools, Android device/ADB, Claude skills and permissions.
- [ ] Windows: transparent borderless overlay; interactive geometry; no focus theft; compact/expanded motion; media session access; DPI and monitor handling.
- [ ] Windows: independently probe notification access with required packaging/identity.
- [ ] Android: user-authorized overlay on real device; safe placement; service lifecycle and media access; permission denial/revocation; screen-off/restart behavior.
- [ ] Record baseline CPU, memory and frame behavior where executable; record policy limitations and fallback options.
- [ ] Write feasibility matrix and ADR decisions. Mark each verified / failed / blocked / unverified.
Gate: builds and reproducible device evidence for critical overlay behavior, or explicit user-approved scope/fallback decision. Emulator alone is insufficient for OEM behavior. Do not proceed automatically.

## Phase 1 — Foundation (weeks 1–2)
- [ ] Initialize native projects and pin toolchain/dependencies.
- [ ] Implement typed events, pure reducer, scheduler, capabilities, widget registry and shared fixtures.
- [ ] Establish formatting, static analysis and CI builds/test commands; document reproducible commands.
Gate: both cores pass equivalent fixtures; no OS dependency in core.

## Phase 2 — Native overlays (weeks 2–4)
- [ ] Windows host, input, DPI, tray, visibility and safe fullscreen behavior.
- [ ] Android service, permission flow, window positioning and lifecycle.
- [ ] Compact/expanded rendering; interruptible motion; reduced-motion behavior.
Gate: actual overlay screenshots/video, no unrelated input blocking or focus theft; no leaked resources on repeated start/stop.

## Phase 3 — MVP widgets (weeks 4–7)
- [ ] Media metadata/control, session switching and removal.
- [ ] Battery and charging; transient alert restoration.
- [ ] Permission-gated notifications; redaction/deduplication; fallback if unsupported.
- [ ] Settings, onboarding, positioning, theme and accessibility.
Gate: core workflows verified on both clients; missing APIs explicitly degrade gracefully.

## Phase 4 — Hardening (weeks 7–8)
- [ ] Run unit/contract/integration/UI tests and soak tests.
- [ ] Profile CPU, memory, battery, latency, frames; compare to baseline.
- [ ] Independent security, code and UX reviews; resolve release blockers.
- [ ] Test sleep, process death, multi-display, fullscreen, permission revocation and OS compatibility.
Gate: evidence against budgets, no unresolved critical/high-severity release blockers, documented exceptions approved by owner.

## Phase 5 — Release (week 9)
- [ ] Sign/package Windows installer or MSIX and Android APK/AAB using user-managed keys.
- [ ] Validate fresh install, upgrade, uninstall, permission onboarding and recovery.
- [ ] Document limitations, privacy practices and distribution compliance.
- [ ] Version release artifacts; record reproducible build and final acceptance results.
Gate: owner approves distribution; no automatic publishing or signing-key access.

## Post-MVP
P1 timers/Pomodoro, volume, Bluetooth/network, monitoring; P2 quick actions, optional weather, carefully scoped phone-PC pairing and sync, conditional calls/navigation; P3 extensibility with isolation and plugin threat model. No server or dynamic executable plugins before separate approval.
