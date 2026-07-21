# Design System

> Last updated: 2026-07-22  
> Status: **Early / inconsistent** — login has a custom dark neon palette; the rest of the app uses Material 3 seed theming. Unify in an upcoming polish pass.

## Brand direction

- Product name: **GAME STATS** / Game Stats Tracker
- Tone: competitive, clean, performance-focused
- Mode: dark-first (current app theme is dark; login is near-black)

## Colors

### Login screen (custom)

| Token | Value | Usage |
|-------|-------|-------|
| Background | `#0D0D0D` | Scaffold |
| Surface | `#1A1A1A` | Input containers |
| Border | `#2A2A2A` | Field borders |
| Accent / neon | `#CCFF00` | Icon, primary CTA energy |
| Primary text | `#FFFFFF` | Titles |
| Secondary text | `#8A8A8A` | Subtitles / hints |

### App shell (Material 3 — current)

- `ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark)`
- Win rate coloring on home is semantic (green-ish high / red-ish low) via local helpers

### Game accent colors (user-selected)

Available on Add Game:

`red`, `orange`, `amber`, `green`, `teal`, `blue`, `indigo`, `purple`, `pink`, `deepOrange`

Stored as ARGB `colorValue` on `Game`.

### Semantic (recommended target)

| Role | Suggested |
|------|-----------|
| Win | Green family |
| Loss | Red family |
| Neutral / muted | Grey 600–700 |
| Error snackbar | Red |
| Success snackbar | Green |

## Typography

| Context | Current |
|---------|---------|
| Login title | Google Fonts **Rajdhani**, 40, w700, letterSpacing 2 |
| Login subtitle | Google Fonts **Inter**, 14, w400, letterSpacing 0.5 |
| App body | Material defaults from theme |

**Upcoming:** decide whether Rajdhani/Inter become global or login-only; ensure `google_fonts` is a proper runtime dependency.

## Spacing

| Token | Value | Where used |
|-------|-------|------------|
| Screen padding | 16 | Most forms/lists |
| Login horizontal | 24 | Login padding |
| Card internal | 16 | Home game cards |
| FAB stack gap | 12 | Dual FABs |
| Section gap | 24 | Forms between field groups |

Corner radius commonly **12** (inputs, cards, icon tiles).

## Components

### Existing patterns

| Component | Notes |
|-----------|-------|
| Game card | Icon tile (60×60, radius 12) + name + match count + win rate |
| Dual FAB | Primary “add match”, small “add game” with distinct `heroTag`s |
| Form fields | Outline borders, radius 12; shared `_inputDecoration` on match forms |
| Icon picker | 56×56 tiles, selected uses game color |
| Color picker | 48×48 circles |
| Stats row | Three stat cards (Matches / Wins / Losses) + linear win-rate bar |
| Streak chip | Green/red translucent container |
| Profile list | Card + ListTiles with chevrons (actions currently no-ops) |
| Snackbars | Green success / red error after mutations |

### Not yet systematized

- Shared `AppButton`, `EmptyState`, `ErrorView`, `StatCard` widgets
- Speed-dial or bottom sheet instead of dual FAB
- Consistent AppBar styling with login brand accent

## Icons

- Primary product: `Icons.sports_esports`
- Navigation: refresh, person, add, videogame_asset
- Game icons: selectable Material set on Add Game (`sports_esports`, `gamepad`, `games`, `casino`, `sports`, `military_tech`, `shield`, `rocket_launch`, `celebration`, `emoji_events`)
- Stored as `iconCodePoint` + MaterialIcons family

## Animations

- Minimal today: Material defaults, `RefreshIndicator`, short delay before pop after save (~300ms)
- No custom motion system yet

## Responsive design rules

- Phone-first single column lists/forms
- No dedicated tablet/desktop layouts yet
- Prefer `ListView` + padding over fixed heights for form screens

## Accessibility standards (targets)

| Rule | Target |
|------|--------|
| Contrast | WCAG AA for text on dark backgrounds (neon accent sparingly) |
| Touch targets | ≥ 48×48 logical pixels |
| Labels | Tooltips on icon-only AppBar actions (partially present) |
| Errors | Form validators + snackbars; prefer inline field errors |
| Semantics | Label image-like icon tiles for screen readers (upcoming) |

## UI guidelines

1. Prefer dark surfaces; avoid pure white full-screen except rare contrast needs.
2. One primary action per screen; secondary actions should be visually quieter.
3. Empty states should always offer a next action (e.g. “Add a game”).
4. Long-press for destructive/secondary game options is acceptable but should be discoverable.
5. Do not hard-code game lists in UI — always use `GameBloc` data.

## Upcoming polish decisions

- [ ] Adopt single seed / brand color system (deep purple vs neon lime)
- [ ] Extract shared form decorations and buttons
- [ ] Document elevation / card styles once theme is locked
- [ ] Align login CTA with Material `FilledButton` theme or custom brand button
