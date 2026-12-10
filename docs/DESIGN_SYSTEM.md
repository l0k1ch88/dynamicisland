# Design system and interaction
Visual language: compact black pill, clear typography, subtle accent color, restrained motion, no decorative clutter. Native system fonts and logical units (DIP/dp). Use shared tokens with per-platform overrides.

| State | Behavior |
|---|---|
| Hidden | Disabled, locked, protected or incompatible fullscreen state |
| Idle | Minimal pill or user-selected hidden mode |
| Compact | Persistent activity summary |
| Expanded | Detailed, accessible controls |
| Transient | Short alert; restore eligible prior state |
| Multi-activity | Primary activity plus secondary indicators |
| Editing | Position, size and customization preview |

Transitions: expand 300–400 ms, collapse 220–300 ms, content fade 120–180 ms, alert 2–4 s, hover 100–150 ms. Interrupt from actual current visual state. Use transforms/opacity where possible; profile changes to window geometry. Do not keep an animation loop running while idle. Reduced motion replaces spring/scale motion with simple crossfade or immediate transition.

## Interaction
Windows: click to expand, click outside or Escape to collapse where appropriate; optional hover; tray access; keyboard traversal without unintended focus capture. Android: tap to expand, explicit collapse, optional long press if it does not interfere with other gestures. Do not intercept touches outside necessary bounds. Expanded controls should have accessible labels and sufficiently large touch targets (48dp on Android); expand geometry rather than crowding compact content. Respect OS font scaling, contrast, screen reader semantics, orientation and safe insets.

## Widget layouts
Media: art, title/artist, status in compact; play/pause, next/previous, progress only when available in expanded. Battery: charging icon and percent; notification: app and redacted preview, optional dismissal if allowed. Timer: remaining time and pause/cancel. No fabricated data when permissions unavailable; show a useful unavailable state.

## Visual acceptance
- No clipping at large text sizes or mixed DPI.
- No visible jump when event interrupts expansion/collapse.
- No touch interception outside island; no unexpected focus theft.
- Activity restoration and dismiss behavior are consistent.
- Verify screenshot pairs and record actual refresh/frame timings.
