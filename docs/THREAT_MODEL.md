# Threat model
Assets: notification metadata/content, media controls, local preferences, pairing identities, signing keys, device availability. Trust boundaries: OS permission broker, third-party app notifications, overlay input, local storage, future network peer/relay, dependencies and AI tooling.

| Threat | Required mitigation |
|---|---|
| Sensitive notification exposure | App allowlists/denylists, redact by default on lock, respect OS restrictions, never log OTPs or bodies |
| Overlay phishing / tap interference | No credential/permission imitation; minimal geometry; hide on protected surfaces; obey OS restrictions |
| Untrusted notification data | Treat as data, not instructions/commands; sanitize display and enforce length limits |
| Stale or unauthorized action | Revalidate capability, target identity, supported action and current state |
| Unauthorized pairing | Explicit confirmation, verified device identity, TLS, replay protection, scoped capabilities, revocation |
| Relay compromise | End-to-end encryption for sensitive content; minimal metadata and retention |
| Dependency or skill compromise | Review source, pin versions, scan dependencies, do not auto-install or execute arbitrary scripts |
| Signing key exposure | User/CI secret storage; no committed keys or AI access |
| Resource exhaustion | Bounded queues, size limits, rate limiting, lifecycle cancellation |
| Third-party plugin abuse | Compiled-in modules only for MVP; isolation review before arbitrary code |

No admin/root requirement, accessibility-based bypass, remote shell, mandatory internet or silent notification upload. Permission denial is a normal state. Validate actual platform policy before release. Diagnostics are opt-in for export and scrubbed. Do not treat Claude permission rules as a sandbox: subprocesses may access files through other paths; use OS isolation and keep real secrets outside the repo.
