# Project Island — Master Development Plan
**Status:** proposed architecture, revision 1.0 | **Platforms:** Windows 11 and Android 11+ (provisional) | **Working title:** Island

## 1. Product vision
Create a lightweight, native, system-wide Dynamic Island-style application with persistent live activities, transient alerts, interactive widgets, smooth motion and deep personalization. Windows uses a desktop overlay; Android uses a user-authorized floating window positioned near the camera cutout when supported. The product must feel like an OS feature without impersonating protected system UI.

Principles: local-first; no mandatory account, ads, tracking or server; low idle CPU and battery drain; explicit permissions; accessible controls; consistent visual identity; modular widgets; independently deployable clients; measurable quality. Native APIs take priority over cross-platform abstractions.

## 2. Technology decisions
| Layer | Windows | Android |
|---|---|---|
| Language | C# | Kotlin |
| Runtime | .NET 10 LTS (verify installed SDK) | Android Runtime |
| UI | WPF/XAML + Win32 window host | Native Views overlay, Compose settings |
| Integration | Win32/WinRT | Android SDK |
| State | MVVM, immutable snapshots, Channels/Tasks | Reducer, StateFlow, coroutines |
| Storage | Versioned JSON, SQLite only if needed | DataStore, Room only if needed |
| Tests | xUnit | JUnit, instrumentation, Macrobenchmark |
| Packaging | MSIX or signed installer, decide in spike | APK/AAB |
| Profiling | ETW, WPA, PerfView | Perfetto, Android Studio, Macrobenchmark |

C# and Kotlin offer the best practical balance of native access, safety, maintainability and development velocity. Electron/webviews add overhead; Flutter, MAUI and React Native still require extensive native overlay bridges; C++ increases maintenance complexity. Rust/KMP are optional later only if measured duplication or performance warrants them. Shared schemas, fixtures and design tokens avoid premature cross-language runtime sharing.

## 3. Architecture
Each native app: OS events -> platform adapter -> bounded event bus -> pure reducer/state store -> activity scheduler -> presentation model -> renderer. User action -> validated dispatcher -> adapter -> resulting event. Use dependency injection at composition root. Core has no dependency on OS APIs or UI. Widget registry, capability manager, settings, diagnostics and explicit lifecycle ownership are first-class. See [architecture](ARCHITECTURE.md) and [contracts](API_CONTRACT.md).

## 4. UI
Hidden, idle, compact, expanded, transient, multi-activity, editing. Compact-to-expanded transitions 300–400 ms, collapse 220–300 ms, content 120–180 ms; interrupts retarget from current visual state. Prefer transforms and opacity; profile real window resize, transparency, blur and shadows. Reduced motion, high contrast, keyboard/touch access, scalable typography. User configuration includes colors, position, dimensions, opacity, visibility, activity selection and animation intensity. See [design system](DESIGN_SYSTEM.md).

## 5. Windows
- Borderless, topmost WPF overlay; evaluate transparent-window rendering vs a composition-based fallback if benchmarks fail. Avoid focus theft; hit-test only required interactive regions; do not use a large invisible input-blocking window.
- GlobalSystemMediaTransportControlsSessionManager for compatible media; Core Audio for volume; GetSystemPowerStatus and power notifications for charging; UserNotificationListener with explicit authorization and compatible app identity/capabilities; native counters for CPU/RAM; OS network/Bluetooth APIs; RegisterHotKey; monitor and session APIs; native tray and per-user startup.
- Test mixed DPI, monitors, fullscreen apps, taskbar positions, virtual desktops, sleep/wake, Explorer restart, remote desktop and accessibility. No administrator rights, secure desktop bypass or exclusive-fullscreen guarantees.
- Notification access and packaging identity are Phase 0 feasibility risks, not assumed working features.

## 6. Android
- WindowManager + TYPE_APPLICATION_OVERLAY, permission explicitly granted; native Views + ValueAnimator initially, Compose for settings. Use bounded overlay geometry, proper touch routing, device insets and configurable cutout position.
- NotificationListenerService for user-authorized notifications; MediaSessionManager/MediaController for accessible media; BatteryManager and power broadcasts; ConnectivityManager callbacks; Bluetooth APIs only as needed; timers via monotonic clock; vibration and display callbacks; DataStore.
- Persistent service requires an OS-compliant lifecycle and valid foreground-service type when applicable. `specialUse` may be appropriate but policy approval is not assured. Test background launch restrictions, screen off, process death, reboot and permission revocation. No root or accessibility-based workarounds. No mandatory internet permission for standalone MVP.
- Overlay windows are below critical system windows. Camera cutout/status-bar behavior varies across OS/OEMs; provide a safe below-status-bar fallback. Respect protected apps/screens. Evaluate native Live Updates separately for eligible app-owned activities.
- Provisional min SDK 30 (Android 11). Choose target/compile SDK from current stable tooling and distribution rules during Phase 0. Test Pixel first, then Samsung/Xiaomi and devices with different cutouts and navigation modes.

## 7. Features and priorities
| Feature | Windows | Android | Phase |
|---|---|---|---|
| Overlay, animations, settings | Yes | Yes | P0 |
| Media metadata and controls | Compatible sessions | Compatible sessions | P0 |
| Battery/charging | Yes | Yes | P0 |
| Notifications | Permission/packaging dependent | Listener access | P0 |
| Timer/Pomodoro | Yes | Yes | P1 |
| Volume | Yes | Evaluate supported events | P1 |
| Bluetooth/network | Yes | Permission/API dependent | P1 |
| CPU/RAM | Yes | Limited app/system metrics | P1 |
| Quick actions/launcher/weather | Evaluate | Evaluate | P2 |
| Calls, navigation, deliveries | Conditional | Conditional | P2 |
| Phone-PC sync | Yes | Yes | P2 |
| Community widgets | Deferred | Deferred | P3 |

Priority defaults: call 100 (if supported), critical battery 90, completed timer 80, important notification 70, charging/connection 60, media 50, active timer 40, monitoring 20, idle 0. Transient alerts restore the previous activity; scheduler deduplicates, expires, rate limits and respects pinning. Compiled-in widgets only until a defensible isolation model exists.

## 8. Backend evolution
MVP: local engine only. P2: Windows ASP.NET Core/Kestrel endpoint, Android OkHttp client, authenticated TLS WebSockets, mDNS/DNS-SD discovery, QR-assisted pairing with verified identity and confirmation on both devices. DPAPI/Android Keystore for credentials; replay prevention, scoped commands and revocation. Discovery never authenticates a device. Remote delivery is best-effort under Android lifecycle constraints.

Optional remote relay: ASP.NET Core Minimal APIs, PostgreSQL, WebSockets or SignalR (select compatible client protocol), FCM for eligible push, Docker/Caddy, GitHub Actions, OpenTelemetry. End-to-end encryption for private payloads; minimize metadata and retention. Separate architecture/security review before enabling networking. No infrastructure in MVP.

## 9. Performance, safety and release
Initial targets: Windows idle CPU <=0.5%, private working set <=100 MB, cold start <=1.5 s; Android PSS <=60 MB, additional idle drain <=2 percentage points/24h; event-to-visible <=100 ms; frame budgets 16.67 ms at 60 Hz and 8.33 ms at 120 Hz. These are hypotheses, not results; measure with release builds and document hardware, method, percentiles and baselines. See [performance](PERFORMANCE.md).

No sensitive notification data in logs; no unauthorized remote actions; no overlay over credential prompts; minimize permissions; never bypass protected surfaces. See [threat model](THREAT_MODEL.md). Package signed Windows/Android artifacts; verify install, upgrade and uninstall. Check current app-store rules before distribution.

## 10. Roadmap and AI development
Provisional nine-week part-time/AI-assisted planning envelope, not a promise: week 1 feasibility; weeks 1–2 core; weeks 2–3 Windows overlay; weeks 3–4 Android overlay; weeks 4–6 integrations; weeks 6–7 customization; weeks 7–8 QA; week 9 release. Real gates supersede dates. See [roadmap](ROADMAP.md), [tests](TEST_PLAN.md), [AI workflow](AI_WORKFLOW.md), and root `CLAUDE.md` / `PROMPT.md`.

## 11. Open decisions
- Actual overlay geometry and input behavior on Android devices; exact cutout appearance is not guaranteed.
- Windows WPF transparent-window GPU/CPU behavior and notification identity requirements.
- Supported OS versions, SDK versions, packaging and distribution policy.
- Actual resource budgets measured on reference and lower-end hardware.
- Feature scope for call/notification actions, sync and third-party plugins.
- Product name, trademark check, license and signing infrastructure.
