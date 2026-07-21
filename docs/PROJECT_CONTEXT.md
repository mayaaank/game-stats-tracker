# PROJECT_CONTEXT.md — Current Working Context

> Evolves frequently. Last updated: 2026-07-22

## One-liner

Flutter local-first game performance tracker: games + matches in Hive, stats derived via BLoC + `StatsCalculator`.

## Current implementation status

### Working (snapshot — pre-refactor)

| Area | Status | Notes |
|------|--------|-------|
| Hive bootstrap in `main.dart` | Done | Boxes `matches`, `games`; adapters registered |
| Match CRUD + Hive | Done | `MatchBloc` → `MatchRepository` → `MatchLocalDataSourceHive` |
| Game CRUD + Hive | Done | `GameBloc` → `GameRepository` → `GameLocalDataSourceHive` |
| Home screen (game list + win rates) | Done | Dual FABs: add match / add game |
| Add Game screen | Done | Name + icon + color pickers |
| Add Match screen | Done | Game dropdown from `GameBloc` |
| Edit Match screen | Done | Prefills from `Match` |
| Game Stats screen | Partial | UI exists; **gameId resolution bug** (see Known issues) |
| Login screen | UI only | Navigates to home; no real auth |
| Profile screen | Stub | Hard-coded player; logout clears nav stack |
| Derived stats | Done | Win rate, streaks, recent form, modes |
| Filters/search in MatchBloc | Implemented | Not fully exposed in UI |
| Auth BLoC | Scaffold only | Empty / unused |
| Remote adapters / APIs | Empty stubs | Zero-byte placeholder files |

### Active sprint

**Sprint goal:** Snapshot current WIP, establish living docs under `docs/`, then refactor & repolish without losing context.

**This session (2026-07-22):**

1. Full codebase audit (context-building pass).
2. Create `docs/` knowledge base (`GROK`, context, TODO, architecture, design-system, roadmap, content).
3. Commit current uncommitted app changes + documentation as a baseline.
4. Defer deep refactor/polish to upcoming work (tracked in TODO + roadmap).

## Known issues (audit findings)

These are documented for the upcoming refactor — **not fixed in this snapshot commit**.

### Critical / correctness

1. **GameStatsScreen uses wrong game id**  
   Builds id as `game.name.toLowerCase().replaceAll(' ', '_')` instead of `game.id`.  
   Home correctly uses `game.id`. Stats screen will miss matches for UUID-based games.

2. **Syntax typo in `MatchBloc._determineErrorType`**  
   Line ends with `return MatchErrorType.duplicate;q` — trailing `q` can break analysis/compile depending on analyzer state. Must remove.

3. **`LoadMatchesByGame` does not filter**  
   Handler loads *all* matches and ignores `event.gameId` for filtering. Stats recalculated for entire set; screen-side filtering is brittle.

### Structural / debt

4. **Duplicate exception definitions**  
   `DuplicateGameException` / `GameNotFoundException` defined in both `game_local_datasource.dart` and `core/exceptions/game_exceptions.dart`. Game BLoC imports core; datasource defines its own.

5. **Orphan / stub files**  
   - `lib/data/datasources/local/MatchLocalDataSource.java` (Java copy of Dart comments — does not belong)  
   - Empty: `bgmi_adapter.dart`, `csgo_adapter.dart`, `valorant_adapter.dart`, remote APIs, `stat_normalizer.dart`, `fake_data.dart`  
   - In-memory `MatchLocalDataSourceImpl` still present alongside Hive implementation  

6. **`google_fonts` in `dev_dependencies`** but imported by production `LoginScreen`.

7. **Auth not wired** — `AuthBloc` / `AuthRepository` unused; login is a decorative gate.

8. **Delete game does not cascade** — deleting a game leaves orphan matches keyed by `gameId`.

9. **Dispatching BLoC events inside `build`** on `GameStatsScreen` (side effect every rebuild).

10. **Long essay comments** in repository/bloc files increase noise; clean during polish.

11. **Tests** — only `test/widget_test.dart`; no unit tests for `StatsCalculator` or repositories.

12. **Profile / content** — placeholder identity (`Player123`).

## Recent progress

- Match-centric architecture with Hive persistence (prior commit).
- Game entity promoted to Hive-backed first-class model (working tree).
- Screens updated for dynamic games instead of hard-coded fake data (working tree).
- Add Game / Edit Match flows added (working tree).
- Documentation baseline established under `docs/` (this session).

## Next priorities (ordered)

1. Fix critical bugs (gameId on stats screen, `;q` typo, stop event-in-build).
2. Unify exceptions under `core/exceptions/`.
3. Cascade delete matches when a game is deleted (or block delete with matches).
4. Move `google_fonts` to main dependencies (or remove and use theme fonts).
5. Delete orphan Java file and empty stubs (or implement intentional placeholders with docs).
6. UI polish pass (design system, dual FAB, empty states, consistency with login neon palette vs Material purple).
7. Unit tests for `StatsCalculator` and repository validation.
8. Decide auth strategy (keep guest mode vs real auth).
9. Design adapter contracts before any real game API work.

## Session wrap-up checklist

When ending a coding day:

1. Review what was implemented this session.
2. Review git status / diff.
3. Update only the sections of docs that changed.
4. Summarize doc updates for the user.
