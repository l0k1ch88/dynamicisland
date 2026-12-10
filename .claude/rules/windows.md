---
paths:
  - "apps/windows/**"
---
# Windows rules
Core must not depend on WPF or interop. Own native handles and subscriptions explicitly. Avoid focus stealing and unrelated input capture. Validate DPI, monitor changes, sleep and unsupported APIs. Do not require administrator privileges. Run actual Windows builds/tests and document packaging limitations.
