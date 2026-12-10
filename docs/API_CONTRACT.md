# Event and action contracts
JSON is for shared schemas, fixtures and future transport. Internally use typed C#/Kotlin objects. `shared/schemas/event.schema.json` is an initial envelope, not a complete production protocol.

```json
{"schemaVersion":1,"eventId":"e-1","type":"media.playback.changed","source":"system.media","activityId":"media:session-123","timestamp":1796904000000,"payload":{"title":"Track title","artist":"Artist","isPlaying":true,"durationMs":215000,"positionMs":42000}}
```

| Event | Payload intent |
|---|---|
| media.playback.changed | Session metadata, playback status, optional duration/position, supported controls |
| media.session.removed | Session identity |
| power.changed | Battery percent nullable, charging state |
| notification.posted / removed | Stable scoped identity, app, redacted preview if allowed |
| timer.changed / completed | Timer identity, remaining duration/state |
| capability.changed | Capability and availability reason |
| display.changed | Local rendering environment changed |

Define typed payload schemas and versioning in Phase 1. Validate schema/version and size at external boundaries; reject unsupported actions and malformed data. Never execute commands derived from notification text. Use stable per-source activity IDs, unique event IDs, deterministic order, and monotonic local deadlines. Out-of-order/duplicate events must not resurrect removed activities; reconcile against current source snapshots after reconnect or overflow.

Action requests: actionId, targetActivityId, type, typed arguments; response: accepted/rejected, safe reason, resulting state via events. Check capability, current session, supported controls and user intent at dispatch time. Local actions do not require serialization. Remote actions require paired peer identity, explicit scope, nonce/replay protection and rate limits. No arbitrary remote shell or raw intent invocation.

Contract fixture files express initial state, ordered inputs and expected state/output; execute equivalent fixtures in both test suites. Start with priority/restoration and deduplication, then add permission revocation, removal, stale updates and rate limits.
