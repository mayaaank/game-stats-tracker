# Architecture

> Last updated: 2026-07-22

## System overview

Game Stats Tracker is a **local-first Flutter client** with no required backend today.

```
┌─────────────────────────────────────────────────────────────┐
│                         UI Screens                          │
│  Login → Home → GameStats / AddGame / AddMatch / EditMatch  │
└───────────────────────────┬─────────────────────────────────┘
                            │ events / states
┌───────────────────────────▼─────────────────────────────────┐
│                     BLoC layer                              │
│   MatchBloc (CRUD, filters, stats)  │  GameBloc (CRUD)      │
│   AuthBloc (unused scaffold)                                │
└───────────────────────────┬─────────────────────────────────┘
                            │
┌───────────────────────────▼─────────────────────────────────┐
│                    Repositories                             │
│   MatchRepository  │  GameRepository  │  AuthRepository     │
│   + StatsCalculator (pure, called from MatchBloc)           │
└───────────────────────────┬─────────────────────────────────┘
                            │
┌───────────────────────────▼─────────────────────────────────┐
│                   Local datasources                         │
│   MatchLocalDataSourceHive  │  GameLocalDataSourceHive      │
│   (interface also has in-memory impl for legacy/testing)    │
└───────────────────────────┬─────────────────────────────────┘
                            │
┌───────────────────────────▼─────────────────────────────────┐
│                     Hive boxes                              │
│   Box<Match>('matches')  │  Box<Game>('games')              │
└─────────────────────────────────────────────────────────────┘
```

Future (not implemented): remote datasources + adapters merge into repositories without changing BLoC contracts.

## Folder organization

| Path | Responsibility |
|------|----------------|
| `lib/main.dart` | Binding, Hive init, adapter register, box open, DI, `MaterialApp` |
| `lib/models/` | Domain models; Hive type adapters via `*.g.dart` |
| `lib/models/derived/` | Ephemeral aggregates (`PerformanceSummary`) |
| `lib/models/normalized/` | Per-game calculated stats (`NormalizedStat`) |
| `lib/models/raw/` | Placeholder for raw API payloads |
| `lib/data/datasources/local/` | Persistence adapters |
| `lib/data/datasources/remote/` | Empty stubs for game APIs |
| `lib/data/adapters/` | Empty stubs for game-specific normalization |
| `lib/data/repositories/` | Validation, orchestration, error wrapping |
| `lib/data/repositories/services/` | Pure calculators |
| `lib/bloc/*/` | Feature BLoCs |
| `lib/core/exceptions/` | Shared domain exceptions |
| `lib/screens/*/` | Feature UI |
| `docs/` | Living project knowledge base |

## Component / screen hierarchy

```
GameStatsApp (MultiBlocProvider)
└── MaterialApp
    └── LoginScreen (home)
        └── HomeScreen
            ├── ProfileScreen
            ├── AddGameScreen
            ├── AddMatchScreen
            └── GameStatsScreen(game)
                └── EditMatchScreen(match)
```

Navigation is imperative `Navigator.push` / `pushAndRemoveUntil` (no named routes / go_router yet).

## Routing structure

| From | To | Trigger |
|------|----|---------|
| Login | Home | Login button (no credential check) |
| Home | Profile | AppBar person icon |
| Home | AddMatch | Primary FAB |
| Home | AddGame | Secondary FAB / empty state |
| Home | GameStats | Tap game card |
| Home | Game options | Long-press game card |
| GameStats | EditMatch | Edit action on match row |
| Profile | Login | Logout (clears stack) |

## Data models

### Match (stored, typeId 0)

| Field | Type | Notes |
|-------|------|-------|
| id | String | UUID; Hive key |
| gameId | String | References Game.id |
| isWin | bool | Outcome |
| mode | String | Free-text mode |
| date | DateTime | Played at |
| score | String | Free-text (e.g. `13-8`, `25-15-10`) |
| source | String | `manual` \| `api` |

### Game (stored, typeId 1)

| Field | Type | Notes |
|-------|------|-------|
| id | String | UUID; Hive key |
| name | String | Display name |
| iconCodePoint | int | Material icon code point |
| colorValue | int | ARGB color int |
| createdAt | DateTime | Sort / metadata |

### Derived (never stored)

- **NormalizedStat** — per-game totals, win rate, streaks, most played mode.
- **PerformanceSummary** — cross-game totals, best/worst game, recent form.

## Data flow

### Add match

1. User fills `AddMatchScreen` → `Match.manual(...)`.
2. `AddMatch` event → `MatchBloc`.
3. `MatchRepository.addMatch` validates → Hive put.
4. Reload all matches → `StatsCalculator` → `MatchAdded` then `MatchLoaded`.
5. UI snackbar + pop.

### Add game

1. User fills `AddGameScreen` → `Game(...)`.
2. `AddGame` event → `GameBloc` → repository → Hive.
3. `GameAdded` then `GameLoaded`.
4. Home rebuilds from `GameBloc`.

### Stats display

1. Home: for each `Game`, read `MatchLoaded.getStatsForGame(game.id)`.
2. Game stats: **currently** derives a slug from `game.name` (bug) instead of `game.id`.

## Design decisions

| Decision | Detail |
|----------|--------|
| Single source of truth | Matches + games in Hive; stats recomputed |
| Repository pattern | Hides storage; future remote merge |
| Transient success states | Snackbar-friendly without losing loaded data |
| Universal match format | Avoids per-game schema explosion early |
| Pure StatsCalculator | Easy unit testing; no I/O |

## Important implementation notes

1. **Hive typeIds** must stay unique and stable (`Match=0`, `Game=1`). Changing fields requires migration strategy.
2. **MatchBloc always reloads full list** after mutations — fine for MVP scale; may need pagination later.
3. **Game delete** does not currently clean matches (`deleteMatchesByGame` exists on match side but is not chained from game delete).
4. **Auth** is not part of the live data path.
5. **Remote adapters** are placeholders (0-byte files); do not assume integration readiness.
6. **Exception split:** prefer consolidating under `lib/core/exceptions/` during refactor.

## Audit snapshot (2026-07-22)

### Entrypoints

- App: `main()` → `GameStatsApp` → `LoginScreen`.
- User actors: local player only (no multi-user roles).

### State / invariants

- Match id uniqueness enforced at datasource.
- Game id uniqueness enforced at datasource.
- Match date must not be in the future (repository validation).
- Win rate = wins / total * 100 when total > 0.
- Current streak positive for wins, negative for losses (StatsCalculator).

### Fragility clusters (refactor targets)

- Game id identity mismatch between home and game stats.
- Side effects in widget `build`.
- Duplicate exception types.
- Unused auth and stub remote layers.

## Future architecture options

- Named routes or `go_router`.
- Feature-first folders (`features/match`, `features/game`).
- Optional remote sync service behind repository.
- Dependency injection package (get_it / riverpod) if graph grows.
