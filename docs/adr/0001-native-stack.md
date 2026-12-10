# ADR 0001 — Native clients with shared contracts
Status: proposed, pending Phase 0.

Context: system overlays depend on native windowing, background execution, permissions and platform APIs. Cross-platform rendering may complicate these integrations.

Decision: C#/.NET/WPF with Win32/WinRT on Windows; Kotlin/native Views with Compose settings on Android. Share schema, test fixtures and tokens rather than runtime code. No remote backend in MVP.

Alternatives: Electron/Tauri/webview, Flutter, MAUI, React Native, C++, Rust and Kotlin Multiplatform. Reject for initial implementation due to overhead, native bridging or added maintenance unless measurement demonstrates otherwise.

Consequences: two implementations require contract tests; better access to native APIs; WPF transparency and Android overlay constraints remain unknown. Revisit after real-device prototypes. Record measurements and fallback decisions in separate ADRs.
