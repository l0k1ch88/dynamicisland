---
name: security-audit
description: Review threat model and security of changes. Use when this workflow is requested or applicable.
---
# Workflow
Read THREAT_MODEL.md. Check OS permissions, untrusted inputs, action validation, notification redaction, secrets, resource bounds, dependencies and future network scope. Return severity, location, impact, remediation and verification steps. Do not access secrets.

Follow root CLAUDE.md and scope restrictions. Read relevant docs and use approved existing skills if available. Report actual evidence, assumptions and blockers.
