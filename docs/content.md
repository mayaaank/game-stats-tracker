# Content

> Last updated: 2026-07-22  
> Source of truth for user-facing copy in the Game Stats Tracker app.

## Product identity

| Element | Copy |
|---------|------|
| App title (`MaterialApp`) | Game Stats Tracker |
| Login brand title | GAME STATS |
| Login tagline | Track your gaming performance |
| Package name | game_stats |

## Navigation titles

| Screen | Title |
|--------|-------|
| Home | My Games |
| Login | (no app bar title; brand in body) |
| Profile | Profile |
| Add Game | Add Game |
| Add Match | Add Match |
| Edit Match | Edit Match |
| Game Stats | `{game.name}` |

## Headlines & empty states

| Context | Copy |
|---------|------|
| Home empty | (empty state invites adding a game — see implementation for exact strings) |
| Add match, no games | No Games Available |
| Add match, no games subtitle | Add a game first |
| Game stats empty | Empty match history messaging (implementation-specific) |

## Form labels & hints

### Add / Edit Match

| Field | Label | Hint |
|-------|-------|------|
| Game | Game | — |
| Result | Result | Win / Loss |
| Mode | Game Mode | Ranked, Casual |
| Score | Score | 13-8 or 25-15-10 |

### Add Game

| Field | Label | Hint |
|-------|-------|------|
| Name | Game Name | e.g., Valorant |
| Icon section | Icon | — |
| Color section | Color | — |

## Validation messages

| Rule | Message |
|------|---------|
| Empty game name | Enter game name |
| No game selected | Select a game |
| No result | Select result |
| Empty mode | Enter mode |
| Empty score | Enter score |

## Feedback (snackbars)

| Event | Copy | Style |
|-------|------|-------|
| Game added | Game added! | Green |
| Match added | Match added! | Green |
| Match updated | Match updated! | Green |
| Errors | Dynamic `state.message` | Red |

## Tooltips

| Control | Tooltip |
|---------|---------|
| Refresh (home) | Refresh |
| Profile (home) | Profile |
| FAB add match | Add Match |
| FAB add game | Add Game |

## Profile (placeholder)

| Element | Copy |
|---------|------|
| Display name | Player123 |
| Email | player123@email.com |
| Menu | Edit Profile, Notifications, Settings, Help & Support |
| Logout | Logout |

> Placeholder only — replace when auth/profile is real.

## CTAs

| Location | CTA |
|----------|-----|
| Login primary | Login / Sign in style button (see login screen for exact label) |
| Empty home | Path to Add Game |
| Logout | Outlined red Logout |

## SEO / store notes

Not applicable as a public marketing website yet. Future store listing ideas:

- **Title:** Game Stats Tracker
- **Short description:** Track wins, losses, and streaks across every game you play.
- **Keywords:** gaming stats, match tracker, win rate, esports journal, offline

## Voice & tone

- Direct and performance-oriented
- Short labels; avoid marketing fluff inside the app
- Prefer “Add Match” / “Win Rate” over playful slang in core UI
- Errors should be human-readable (repository messages currently technical — improve in polish)

## Content change log

| Date | Change |
|------|--------|
| 2026-07-22 | Baseline captured from current screens |
