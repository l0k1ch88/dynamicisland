# Architecture and repository boundaries

```mermaid
flowchart TD
  OS[OS events] --> A[Platform adapters]
  A --> B[Bounded event bus]
  B --> R[Reducer and state store]
  R --> S[Activity scheduler]
  S --> P[Presentation model]
  P --> UI[Native renderer]
  UI --> D[Validated action dispatcher]
  D --> A
  C[Capability manager] --> S
  G[Settings and widget registry] --> S
```

## Responsibilities
| Module | Owns |
|---|---|
| Core | Events, immutable state, activity lifecycle, arbitration, widget interfaces |
| Platform | OS callbacks, permissions, native commands and resource disposal |
| Presentation | Layout, gestures, animation, accessibility and input routing |
| Composition root | Dependency injection, lifecycle, settings and service startup |
| Shared | Schemas, design tokens, fixtures; no native binary dependencies |

Core references no platform or UI. Presentation consumes snapshots; never directly invokes OS control APIs. Platform emits normalized events and handles validated actions. OS callbacks must not mutate view state directly. Serialize reducer transitions on one logical dispatcher; bound queues, coalesce replaceable state, prioritize removal/revocation, handle overflow by resnapshotting. Never block UI threads. Use monotonic clocks for deadlines and wall clock only for human time/interchange. Every subscription and coroutine/task has an owner and cancellation path.

## Windows layout
```
apps/windows/
  Island.sln
  src/Island.App/           # Overlay, Settings, Controls, Tray, Animations
  src/Island.Core/          # Events, State, Activities, Scheduling, Interfaces
  src/Island.Platform.Windows/ # Media, Audio, Power, Notifications, Displays, Interop
  tests/Island.Core.Tests/
  tests/Island.Platform.Tests/
```
WPF host with explicit Win32 interop, per-monitor DPI awareness, no activation unless interaction requires it. Start with one overlay on a selected monitor. Bound actual window size and test hit-testing. Tray supplies disable, settings, exit and diagnostics. Probe packaged notification support separately.

## Android layout
```
apps/android/
  app/       # Composition root, onboarding, Compose settings
  core/      # Model, engine, events, scheduler, preferences interfaces
  overlay/   # Service, window, renderer, animation, positioning
  platform/  # Media, notifications, battery, connectivity, display
  feature/   # Widget implementations
  benchmark/ # Instrumentation and performance tests
```
Keep Gradle module count proportionate to code; initially package boundaries may substitute for modules if build time is excessive. Own WindowManager windows in the overlay service; idempotently remove windows and listeners on shutdown. Reconcile capabilities after permission changes and process recreation. Native Views overlay; Compose settings. Persist preferences, not transient notification content.

## Widget contract
```csharp
public interface IIslandWidget {
    string Id { get; }
    int DefaultPriority { get; }
    WidgetCapabilities Capabilities { get; }
    Task ActivateAsync(CancellationToken ct);
    Task DeactivateAsync(CancellationToken ct);
    WidgetState Reduce(WidgetState current, IslandEvent evt);
    Task<ActionResult> ExecuteAsync(WidgetAction action, CancellationToken ct);
}
```
Equivalent Kotlin interface uses suspend functions. Reducers must be pure; side effects belong to adapters/dispatcher. Each widget declares capability requirements, supported events/actions, and compact/expanded presentation models. Avoid exposing native handles or raw intents through shared contracts. Activity scheduler restores prior eligible activities and handles expiry, pinning and deterministic tie-breaks (priority, event order, stable ID).

## Persistence
Atomic versioned preferences with defaults, migrations, corrupt-file recovery and user-controlled reset. No database until a justified use case. Do not persist notification bodies by default. Sync is deferred; use separate authenticated transport, scope authorization per action and define reconnect/resnapshot semantics before implementation.
