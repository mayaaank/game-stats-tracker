# Game Stats Tracker

Flutter app for tracking personal gaming performance across multiple games. Local-first: games and matches persist in Hive; stats (win rate, streaks) are derived, never stored.

## Documentation

All long-term project context lives under **`docs/`**:

| Doc | Purpose |
|-----|---------|
| [docs/GROK.md](docs/GROK.md) | Permanent project knowledge for agents & developers |
| [docs/PROJECT_CONTEXT.md](docs/PROJECT_CONTEXT.md) | Current sprint & working context |
| [docs/TODO.md](docs/TODO.md) | Tasks, bugs, debt |
| [docs/architecture.md](docs/architecture.md) | System architecture |
| [docs/design-system.md](docs/design-system.md) | UI tokens & guidelines |
| [docs/roadmap.md](docs/roadmap.md) | Milestones |
| [docs/content.md](docs/content.md) | User-facing copy |

## Getting started

```bash
flutter pub get
flutter run
```

Requires Flutter with Dart SDK `>=3.0.0 <4.0.0`.

## Status

MVP in progress. Core match/game CRUD works; refactor and polish are tracked in `docs/TODO.md` and `docs/roadmap.md`.
