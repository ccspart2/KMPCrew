# Design system (mirror)

**Source of truth:** <Design System artifact URL> · **Last synced:** YYYY-MM-DD by the Designer

This file is a transcription of the Design System artifact for agents that cannot open artifacts.
Only the Designer edits it, always after the artifact. Material 3 role vocabulary on every target;
light and dark together. Superseded text is deleted from the body and recorded in §11.

## 1. Brand & voice

## 2. Colour
Seed: · Scheme: static / dynamic (Android)

| Role | Light | Dark |
|---|---|---|
| primary / onPrimary / primaryContainer / onPrimaryContainer | | |
| secondary … / tertiary … | | |
| surface / surfaceContainerLowest…Highest / onSurface / onSurfaceVariant | | |
| outline / outlineVariant | | |
| error / onError / errorContainer / onErrorContainer | | |

### Extensions (no M3 role)
| Token | Why no M3 role fits | Light | Dark |
|---|---|---|---|

## 3. Typography
| Role | Family | Weight | Size (sp) | Line height | Tracking |
|---|---|---|---|---|---|
| displayLarge … labelSmall (15 roles) | | | | | |

## 4. Shape
| Step | Radius | Used by |
|---|---|---|
| extraSmall / small / medium / large / extraLarge / full | | |

## 5. Spacing
Base grid 4. `xxs` 4 · `xs` 8 · `s` 12 · `m` 16 · `l` 24 · `xl` 32 · `xxl` 48

## 6. Elevation

## 7. Motion
Durations, easing, which pattern for which transition; reduced-motion behaviour on each platform.

## 8. Components
### 8.1 <Component>
Anatomy · States · Tokens consumed · Touch target (Android dp / iOS pt) · Accessibility contract

## 9. Adaptive rules and targets
Window size classes; what changes on tablet, desktop and web.

## 10. Platform mapping
Compose Multiplatform on iOS: only the iOS overrides (back navigation, sheets, haptics, safe areas).
SwiftUI on iOS: the full mapping.

| Token | Compose | SwiftUI |
|---|---|---|
| colour role | `MaterialTheme.colorScheme.<role>` | asset-catalog colour `<Name>` (light / dark) |
| type role | `MaterialTheme.typography.<role>` | Dynamic Type `.<style>` + weight |
| shape step | `MaterialTheme.shapes.<step>` | radius in pt |
| spacing step | token in dp | pt |

## 11. Decision log
| Date | Decision | Supersedes | Why |
|---|---|---|---|
