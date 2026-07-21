# TODO.md — Tasks, Bugs, Debt

> Last updated: 2026-07-22

## Pending — Critical bugs (upcoming refactor)

- [ ] Fix `GameStatsScreen` to use `game.id` instead of name-derived slug
- [ ] Remove trailing `q` typo in `MatchBloc._determineErrorType` (`duplicate;q`)
- [ ] Stop dispatching `LoadMatchesByGame` inside `build()`; use `initState` / route entry / BlocListener pattern
- [ ] Make `LoadMatchesByGame` actually filter by `gameId` (or remove event if redundant)

## Pending — Correctness & data integrity

- [ ] Cascade-delete matches when a game is deleted, **or** prevent delete when matches exist
- [ ] Ensure match `gameId` always references a stored `Game.id` (validation in repository)
- [ ] Unify game exceptions: single source in `core/exceptions/game_exceptions.dart`, import everywhere
- [ ] Align match exceptions: datasource should use `core/exceptions/match_exceptions.dart` consistently
- [ ] Verify Hive adapters regenerate cleanly after model changes (`build_runner`)

## Pending — Dependencies & project hygiene

- [ ] Move `google_fonts` from `dev_dependencies` to `dependencies` (used by login)
- [ ] Remove orphan `lib/data/datasources/local/MatchLocalDataSource.java`
- [ ] Decide fate of empty stubs (adapters, remote APIs, `stat_normalizer`, `fake_data`) — delete or scaffold with TODO comments
- [ ] Decide if in-memory `MatchLocalDataSourceImpl` is kept for tests only; if so, document and use only in tests
- [ ] Clean or trim large historical comment blocks in repository/bloc files during polish

## Pending — Features / product

- [ ] Wire or deliberately remove unused `AuthBloc` / `AuthRepository`
- [ ] Guest / skip-login path vs real authentication decision
- [ ] Profile screen: real user identity, stats overview, settings stubs
- [ ] Expose match filters/search in UI (events already exist on `MatchBloc`)
- [ ] Date picker on add/edit match (currently defaults to `DateTime.now()`)
- [ ] Edit Game flow (icon/color/name)
- [ ] Overall performance dashboard (uses `PerformanceSummary` if desired)
- [ ] Confirm-delete dialogs for game and match

## Pending — UI polish (later pass)

- [ ] Unify theme: login uses neon lime `#CCFF00` + near-black; rest of app uses Material 3 deep purple seed — pick one system
- [ ] Dual FAB layout polish / speed-dial pattern
- [ ] Empty states, error retries, loading skeletons
- [ ] Accessibility: contrast, labels, large text
- [ ] Responsive layout for tablets / desktop targets

## Pending — Testing

- [ ] Unit tests: `StatsCalculator` (streaks, win rate, modes, empty lists)
- [ ] Unit tests: `MatchRepository` / `GameRepository` validation
- [ ] Bloc tests: `MatchBloc`, `GameBloc` happy path + errors
- [ ] Widget tests: home empty state, add match form validation
- [ ] Fix/update `widget_test.dart` to match real app bootstrap (Hive)

## Pending — Future enhancements

- [ ] Design game API adapter contract (Valorant / BGMI / CSGO stubs)
- [ ] Offline-first sync strategy when remote appears
- [ ] Export / import match history (JSON)
- [ ] Charts for trends (`calculateTrend` already exists)
- [ ] K/D and placement helpers already in calculator — surface in UI when score formats match

## Completed

- [x] Flutter project scaffold
- [x] Match-centric architecture with Hive persistence
- [x] `MatchBloc` CRUD + filters + derived stats orchestration
- [x] `StatsCalculator` pure functions
- [x] Game model as Hive entity + `GameBloc` CRUD
- [x] Home, Add Game, Add Match, Edit Match screens (WIP quality)
- [x] Day 1 documentation baseline under `docs/`
- [x] Snapshot commit of current working tree (pre-refactor)

## Bugs log

| ID | Description | Severity | Status |
|----|-------------|----------|--------|
| BUG-001 | GameStatsScreen uses name slug as gameId | High | Open |
| BUG-002 | `duplicate;q` typo in MatchBloc | High | Open |
| BUG-003 | Event dispatched in `build()` on GameStatsScreen | Medium | Open |
| BUG-004 | LoadMatchesByGame ignores gameId filter | Medium | Open |
| BUG-005 | google_fonts only in dev_dependencies | Medium | Open |
| BUG-006 | Duplicate Game exception classes | Low | Open |
| BUG-007 | Orphan matches after game delete | Medium | Open |

## Technical debt

| Item | Impact | Notes |
|------|--------|-------|
| Dual exception sources | Confusion / wrong catch types | Unify in core |
| Empty adapter/API files | Noise in tree | Delete or implement |
| Java file in `lib/` | Confusing to tools | Delete |
| Essay-style comments | Maintainability | Trim on polish |
| No test suite depth | Regression risk | Add before large refactors |
| Theme inconsistency | Visual polish | design-system.md |

## Improvements (nice-to-have)

- [ ] Sealed match events/states (parity with Game BLoC style)
- [ ] Shared form widgets for match fields
- [ ] Constants for box names (`matches`, `games`)
- [ ] Logging / crash reporting for production
- [ ] i18n readiness
