# GROK.md — Permanent Project Knowledge

> Primary agent instructions for this repository. Prefer this over any root-level agent file.
> Last reviewed: 2026-07-22 (Day 1 documentation baseline)

## Project overview

**Game Stats Tracker** is a Flutter mobile app for tracking personal gaming performance across multiple games. Users add games, log matches (win/loss, mode, score), and view derived statistics (win rate, streaks, match history).

This is **not** a multiplayer or competitive platform backend — it is a local-first personal tracker with room for future API-backed match import.

## Tech stack

| Layer | Choice |
|-------|--------|
| Framework | Flutter (Dart SDK `>=3.0.0 <4.0.0`) |
| State management | `flutter_bloc` + `equatable` |
| Local persistence | Hive + `hive_flutter` |
| IDs | `uuid` |
| Date formatting | `intl` |
| Codegen | `hive_generator` + `build_runner` |
| Lint | `flutter_lints` |
| Fonts (login UI) | `google_fonts` (currently under `dev_dependencies` — see TODO) |

## Architecture summary

**Match-centric architecture:**

1. **Stored entities:** `Match` (typeId 0), `Game` (typeId 1) in Hive boxes `matches` / `games`.
2. **Derived entities (never stored):** `NormalizedStat`, `PerformanceSummary` via `StatsCalculator`.
3. **Data flow:** UI → BLoC events → Repository → LocalDataSource (Hive) → BLoC states → UI.
4. **Rule:** Screens never talk to Hive or repositories directly; only through BLoCs.

```
lib/
├── main.dart                 # Hive init, DI, MultiBlocProvider
├── models/                   # Domain models + Hive adapters
│   ├── match.dart / game.dart
│   ├── derived/              # PerformanceSummary
│   ├── normalized/           # NormalizedStat
│   └── raw/                  # Future raw API payloads
├── data/
│   ├── datasources/local/    # Hive + abstract interfaces
│   ├── datasources/remote/   # Stubs (empty) — future APIs
│   ├── adapters/             # Stubs (empty) — game-specific adapters
│   ├── mappers/              # Stubs — stat normalizer
│   └── repositories/         # MatchRepository, GameRepository, Auth
│       └── services/         # StatsCalculator (pure functions)
├── bloc/
│   ├── match/                # Full CRUD + filters + stats
│   ├── game/                 # Full CRUD
│   └── auth/                 # Scaffold only (not wired)
├── core/exceptions/          # Domain exceptions
└── screens/                  # Feature UI
    ├── login/
    ├── home/
    ├── add_game/
    ├── add_match/
    ├── edit_match/
    ├── game_stats/
    └── profile/
```

## Coding conventions

- **Immutability:** Models use `const` constructors, `copyWith`, and Equatable `props`.
- **Sealed events/states:** Prefer sealed classes for BLoC events/states (Game BLoC already uses sealed events/states).
- **Repository boundary:** BLoCs call repositories only; repositories call datasources only.
- **Derived stats:** Always recompute via `StatsCalculator`; do not persist win rates/streaks.
- **Hive keys:** Use entity `id` as Hive box key.
- **Transient success states:** Emit short-lived states (`MatchAdded`, `GameAdded`, etc.) then transition to loaded state so UI can show snackbars.
- **Comments:** Prefer short purpose headers over large “WHY THIS STRUCTURE?” essay blocks over time (existing long comment blocks are historical; clean up during refactor).

## Development rules

1. Do not store derived stats in Hive.
2. Keep `Match` game-agnostic (universal fields: `id`, `gameId`, `isWin`, `mode`, `date`, `score`, `source`).
3. When adding a game title, prefer user-created `Game` entities over hard-coded game lists.
4. After feature work, update `docs/PROJECT_CONTEXT.md` and `docs/TODO.md`.
5. Architecture changes must update `docs/architecture.md`.
6. Design tokens / reusable UI decisions go in `docs/design-system.md`.
7. Prefer small, focused commits; use conventional commits with optional Co-Authored-By trailers when agent-assisted.

## Documentation map

All long-term context lives under `docs/`:

| File | Purpose | Update frequency |
|------|---------|------------------|
| `docs/GROK.md` | Permanent project knowledge | Rare (stack/conventions) |
| `docs/PROJECT_CONTEXT.md` | Current sprint / working context | Every session |
| `docs/TODO.md` | Tasks, bugs, debt | As work completes |
| `docs/architecture.md` | System design | When architecture changes |
| `docs/design-system.md` | UI tokens & guidelines | When design decisions change |
| `docs/roadmap.md` | Milestones | When milestones move |
| `docs/content.md` | User-facing copy | When copy changes |

## Engineering decisions (locked for now)

| Decision | Rationale |
|----------|-----------|
| Hive over SQLite | Simple key-value, Flutter-friendly, good for MVP |
| BLoC over Riverpod/GetX | Explicit event/state, testable orchestration |
| Manual match entry first | No API keys; works offline immediately |
| Game as first-class Hive entity | Users define their own library of games |
| Stats recalculated on every load/mutation | Correctness over premature caching |

## What not to do (yet)

- Do not rewrite the entire app in a different architecture mid-feature.
- Do not wire real auth until product requirements for accounts are clear.
- Do not implement game APIs until adapter contracts and rate limits are designed.
- Prefer incremental refactor/polish passes over big-bang rewrites.
