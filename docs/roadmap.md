# Roadmap

> Last updated: 2026-07-22

## Current milestone

### M0 — Baseline snapshot & knowledge base (in progress / completing this session)

- Capture working Game + Match Hive flows as-is
- Establish living documentation under `docs/`
- Commit WIP without deep refactor
- Track bugs and polish items for next milestone

**Exit criteria**

- [x] Docs suite exists (`GROK`, `PROJECT_CONTEXT`, `TODO`, architecture, design-system, roadmap, content)
- [ ] Snapshot commit on a branch / main as agreed
- [x] Known issues catalogued for refactor

## Upcoming milestones

### M1 — Correctness refactor (next)

Focus: make existing features trustworthy without expanding scope.

- Fix gameId identity bugs on stats screen
- Fix MatchBloc syntax typo
- Remove event-in-build side effects
- Unify exceptions under `core/exceptions`
- Cascade or guard game delete
- Dependency hygiene (`google_fonts`, orphan Java, empty stubs)
- Minimal unit tests for StatsCalculator + repositories

**Exit criteria:** core happy paths work end-to-end for UUID games; no known high-severity bugs in TODO.

### M2 — UI polish & design system lock

- Single theme (login + app shell aligned)
- Shared components (empty/error/stat card)
- FAB / navigation polish
- Profile content improvements
- Accessibility pass

### M3 — Product depth

- Match date picker, filters UI, search UI
- Edit game
- Performance overview using `PerformanceSummary`
- Export/import JSON
- Charts / trends from existing calculator helpers

### M4 — Auth decision

- Either real auth (provider TBD) **or** first-class guest mode with no fake login gate
- Wire or remove AuthBloc

### M5 — External game data (optional / later)

- Adapter contracts for Valorant / BGMI / CS / etc.
- Remote datasources + merge policy
- Rate limiting, credentials, consent

## Completed milestones

### Flutter project bootstrap

- Initial Flutter multi-platform scaffold
- README starter

### Match-centric architecture (prior PR)

- Match model + Hive
- MatchBloc orchestration
- StatsCalculator derived stats
- Local repository pattern

### Dynamic games (working tree — snapshot)

- Game Hive model + GameBloc
- Add Game screen
- Home driven by GameBloc
- Add/Edit Match use live games

## Feature roadmap (high level)

| Feature | Status |
|---------|--------|
| Manual match logging | Done (polish pending) |
| Multi-game library | Done (polish pending) |
| Derived win rate / streaks | Done |
| Edit match | Done |
| Edit game | Not started |
| Real authentication | Not started |
| API match import | Not started |
| Charts / trends UI | Not started |
| Cloud sync | Not started |
| Social / sharing | Out of scope for now |

## Future plans (ideas, not committed)

- Widget / home-screen glance stats (platform-specific)
- Achievement badges for streaks
- Season / ranked period grouping
- Multi-device sync
- Desktop-optimized layouts

## Progress log

| Date | Note |
|------|------|
| 2026-01 | Project init; match architecture with Hive |
| 2026-01–04 | Game entity, screens, dual BLoC wiring (uncommitted WIP) |
| 2026-07-22 | Documentation baseline + audit; snapshot commit preparation |
