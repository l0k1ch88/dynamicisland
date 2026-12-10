# Performance plan
All values are provisional budgets, not measured performance claims.

| Metric | Target | Measurement |
|---|---|---|
| Windows idle CPU | <=0.5% total machine CPU | ETW/PerfView, 10-minute settled idle trace |
| Windows private working set | <=100 MB | Release build, steady state |
| Windows cold start | <=1.5 s | Process launch to usable overlay, multiple runs |
| Android PSS | <=60 MB | adb dumpsys meminfo / profiler, stable compact overlay |
| Android idle battery | <=2 percentage points/24h additional | Matched baseline vs overlay, screen/network conditions controlled |
| Event-to-visible | <=100 ms p95 | Monotonic event timestamp to rendered update |
| Frame budget | 16.67 ms at 60 Hz; 8.33 ms at 120 Hz | Frame timing distributions and missed-vsync rate |

Use release builds, warmed and cold cases separately, identical test conditions, exact OS/device/build identifiers and repeated trials. Compare against no-overlay baseline. Report p50/p95/p99 where sensible, not just averages. Initial hardware: ASUS TUF A15 and Pixel 7 if available; also test lower-end devices. Avoid extrapolating battery results from short runs without caveats.

Optimization: callback-driven events, no idle rendering, bounded queues/artwork caches, coalescing, lazy modules, cancel tasks, unsubscribe listeners, interpolate playback position when visible, no network in MVP, suspend unnecessary work when screen off. Profile transparent WPF rendering and actual window geometry separately. Android: Perfetto, Macrobenchmark, Baseline Profiles if proven helpful for Compose settings. Windows: ETW/WPA/PerfView and .NET diagnostics.

## Benchmark record template
Commit/build; hardware/OS; display refresh; scenario; baseline; run count/duration; raw trace path; metric/percentile; pass/fail; limitations; follow-up. Never invent data.
