# First Claude Code prompt — Phase 0

Act as lead software architect and principal engineer for Project Island. Read CLAUDE.md, HANDOFF.md, docs/PLAN.md, docs/ARCHITECTURE.md, docs/ROADMAP.md and docs/AI_WORKFLOW.md. Inspect repository, installed SDKs, actual skills, agents, build tools and physical-device availability. Do not install or change system software without approval.

Execute Phase 0 only. Create a feasibility matrix with testable requirements, candidate native APIs, fallback designs and evidence. Delegate independent Windows and Android research/implementation and read-only reviews using available specialized agents and approved skills.

Windows proof of concept: C#/.NET/WPF + Win32; borderless transparent topmost overlay; interactive geometry and non-interference outside it; no unexpected activation; smooth compact-to-expanded motion; compatible system media session access; multi-monitor/DPI awareness. Separately probe notification access and packaging identity. Record WPF transparency rendering constraints.

Android proof of concept: Kotlin native Views + WindowManager; explicitly authorized overlay; compliant service and permission lifecycle; configurable cutout placement and below-status-bar fallback; smooth transitions; compatible media session access; permission denial/revocation, screen off and process recovery. No root, accessibility workaround or protected UI bypass. Verify supported API levels and foreground-service policy before selecting manifest declarations.

Both prototypes must be independently buildable and narrowly scoped. No cloud backend, Flutter, Electron, MAUI, React Native or unrelated widgets. Establish exact build/test commands and record results. If device access is unavailable, label unverified behavior and provide reproducible manual steps. Measure initial resource use where possible. Do not fabricate benchmarks or claim unexecuted tests passed.

Deliver source changes, feasibility matrix, ADRs, tests and evidence paths, review findings and updated HANDOFF.md. Stop at the Phase 0 gate with a clear go/no-go recommendation and explicit unresolved risks; do not proceed to Phase 1 without approval.
