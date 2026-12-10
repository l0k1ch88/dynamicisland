# Claude Code operating model
Root `CLAUDE.md` is persistent guidance. `.claude/rules/` contains focused conventions; `.claude/agents/` contains specialist prompts; `.claude/skills/` contains project-specific workflows. `HANDOFF.md` records verified state across sessions. Review local configuration with `/permissions` and `/hooks` where supported. No model or broad auto-approval is forced.

## External skills to evaluate (not bundled or installed)
| Skill | Use | Scope caveat |
|---|---|---|
| [Hallmark](https://github.com/nutlope/hallmark) | Design review | Adapt web guidance to native XAML/Views/Compose |
| [Cloudflare security audit](https://github.com/cloudflare/security-audit-skill) | Security review | Supplement with native OS and Android threat modeling |
| [Alibaba open code review](https://github.com/alibaba/open-code-review) | Independent review | Inspect actual supported languages/workflow |
| [Callstack agent-device](https://github.com/callstack/agent-device) | Android device interaction | Verify device/tool support; not a substitute for instrumentation |
| [Compose performance guidance](https://developer.android.com/agents/skills/jetpack-compose/jetpack-compose-performance/skill) | Compose optimization | Use only for relevant paths |

Before use, inspect local installation, licenses, source, instructions and execution permissions. Pin reviewed revisions where possible. These external links are carried over from the prior plan; installation and compatibility have not been tested. If a skill is unavailable, use the built-in project workflow and native tooling; never pretend it ran.

## Agent orchestration
Lead architect coordinates scope/ADRs. Windows and Android engineers own separate native directories; backend engineer owns contracts/core proposals; UX engineer owns design review; QA, security, performance and code reviewers independently report findings. Use separate Git worktrees for parallel implementation only after shared contracts are agreed. One owner per file; integrate with tests. Read-only reviewer tools are intentionally constrained; request an implementation agent to remediate findings.

## Repeatable feature workflow
Requirements -> architecture -> acceptance tests -> smallest vertical slice -> build/run -> independent review -> fixes -> integration -> handoff. Use `/plan-feature`, `/windows-native`, `/android-native`, `/build-widget`, `/design-review`, `/performance-audit`, `/security-audit`, `/test-feature`, `/release-check`, `/handoff` as appropriate. Do not proceed across phase gates silently. Report actual tool output, blocked tests and assumptions.

## Permission and hook strategy
The supplied settings use conservative deny rules for common secret paths and confirmation rules for high-impact commands. They are not comprehensive security enforcement. Review against your CLI version and existing user settings. No hooks are enabled initially because build commands and platform shell are unverified. After validation, consider SessionStart for handoff summary, PreToolUse for sensitive operation checks, PostToolUse for cheap formatting, Stop for evidence/handoff checks and PreCompact for state preservation. Review scripts and use explicit exit semantics; never run full builds on every edit. No automatic deploy, push, installation or destructive commands.

Official references: [settings](https://code.claude.com/docs/en/settings), [permissions](https://code.claude.com/docs/en/permissions), [skills](https://code.claude.com/docs/en/skills), [subagents](https://code.claude.com/docs/en/sub-agents), [hooks](https://code.claude.com/docs/en/hooks).
