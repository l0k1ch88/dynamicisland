# Testing and evidence
| Level | Cases |
|---|---|
| Unit | Reducer, priority, pinning, expiry, ties, deduplication, cancellation |
| Contract | Same JSON fixtures and expected state in C# and Kotlin |
| Integration | Media, power, notifications, capabilities, listener lifecycle |
| UI | Expand/collapse, settings, touch/click, keyboard/accessibility |
| Visual | Compact/expanded, large fonts, mixed DPI, cutouts, orientation |
| Performance | Startup, idle CPU/PSS, battery, frame timing, latency |
| Security | Denied/revoked permissions, redaction, malformed payloads, action scope |
| Soak | Extended idle and rapid mixed activity events, restart/sleep/recovery |

## Critical scenarios
1. Media playing -> charger connects -> temporary alert -> restore same eligible media session.
2. Notifications arrive in burst mid-animation; no unbounded queue or stuck transition.
3. Session removed while expanded; no stale controls or resurrection.
4. Permission revoked while active; clear affected content, stop callbacks, explain recovery.
5. Windows multi-monitor mixed DPI (100/125/150/200%), hotplug, taskbar, fullscreen, lock, sleep, Explorer restart, remote desktop.
6. Android centered/offset/no cutout, rotation, gesture/3-button navigation, screen off, process death, reboot, protected screen, OEM restrictions.
7. Repeated service/window start/stop; no leaked windows, listeners, tasks or memory growth.
8. P2 pairing: wrong peer identity, replay, disconnect, revocation, expired token, unsupported action.

Run xUnit and JUnit on every core change; instrumentation/device tests for integration. CI uses Windows and Android-capable runners with pinned SDK versions established in Phase 0. Device automation can supplement but not replace native tests. Record command, exit code, build/device, results and artifact paths. A generated test is not an executed test. Explicitly distinguish passed, failed, skipped and blocked.
