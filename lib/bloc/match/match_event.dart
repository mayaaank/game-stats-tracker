// ============================================================================
// FILE: lib/bloc/match/match_event.dart
// PURPOSE: Define all possible user actions related to matches
// RULE: Events are what happened. Past tense. "User did X"
// ============================================================================

import 'package:equatable/equatable.dart';
import '../../models/match.dart';

/// Base class for all match events
/// Events represent intentions/actions from UI
/// They flow one direction: UI → BLoC
sealed class MatchEvent extends Equatable {
  const MatchEvent();

  @override
  List<Object?> get props => [];
}

// ============================================================================
// READ EVENTS
// ============================================================================

/// Load all matches (app start, refresh)
/// UI: HomeScreen calls this on mount
class LoadMatches extends MatchEvent {
  const LoadMatches();
}

/// Load matches for specific game
/// UI: GameStatsScreen calls this with gameId
class LoadMatchesByGame extends MatchEvent {
  final String gameId;

  const LoadMatchesByGame(this.gameId);

  @override
  List<Object?> get props => [gameId];
}

/// Refresh matches (pull-to-refresh)
/// UI: User pulls down on HomeScreen
class RefreshMatches extends MatchEvent {
  const RefreshMatches();
}

// ============================================================================
// CREATE EVENT
// ============================================================================

/// Add new match
/// UI: AddMatchScreen dispatches this when user saves form
class AddMatch extends MatchEvent {
  final Match match;

  const AddMatch(this.match);

  @override
  List<Object?> get props => [match];
}

/// Add multiple matches (bulk import from API)
/// UI: Import screen or background sync
class AddMultipleMatches extends MatchEvent {
  final List<Match> matches;

  const AddMultipleMatches(this.matches);

  @override
  List<Object?> get props => [matches];
}

// ============================================================================
// UPDATE EVENT
// ============================================================================

/// Update existing match
/// UI: Edit screen dispatches this after user modifies match
class UpdateMatch extends MatchEvent {
  final Match match;

  const UpdateMatch(this.match);

  @override
  List<Object?> get props => [match];
}

// ============================================================================
// DELETE EVENTS
// ============================================================================

/// Delete single match
/// UI: Swipe-to-delete or delete button
class DeleteMatch extends MatchEvent {
  final String matchId;

  const DeleteMatch(this.matchId);

  @override
  List<Object?> get props => [matchId];
}

/// Delete all matches for a game
/// UI: Game settings screen "Clear History"
class DeleteMatchesByGame extends MatchEvent {
  final String gameId;

  const DeleteMatchesByGame(this.gameId);

  @override
  List<Object?> get props => [gameId];
}

/// Clear all matches (dangerous)
/// UI: Settings screen "Clear All Data" with confirmation
class ClearAllMatches extends MatchEvent {
  const ClearAllMatches();
}

// ============================================================================
// FILTER/SEARCH EVENTS (Future)
// ============================================================================

/// Filter matches by date range
/// UI: Filter screen with date pickers
class FilterMatchesByDateRange extends MatchEvent {
  final DateTime startDate;
  final DateTime endDate;

  const FilterMatchesByDateRange({
    required this.startDate,
    required this.endDate,
  });

  @override
  List<Object?> get props => [startDate, endDate];
}

/// Filter matches by result (wins only, losses only)
/// UI: Toggle filter in GameStatsScreen
class FilterMatchesByResult extends MatchEvent {
  final bool? isWin; // null = show all, true = wins only, false = losses only

  const FilterMatchesByResult(this.isWin);

  @override
  List<Object?> get props => [isWin];
}

/// Filter matches by game mode
/// UI: Mode filter dropdown
class FilterMatchesByMode extends MatchEvent {
  final String? mode; // null = show all modes

  const FilterMatchesByMode(this.mode);

  @override
  List<Object?> get props => [mode];
}

/// Search matches by keyword
/// UI: Search bar in match history
class SearchMatches extends MatchEvent {
  final String query;

  const SearchMatches(this.query);

  @override
  List<Object?> get props => [query];
}

/// Clear all active filters
/// UI: "Clear Filters" button
class ClearFilters extends MatchEvent {
  const ClearFilters();
}

// ============================================================================
// WHY THIS STRUCTURE?
// ============================================================================
/*
1. SEALED CLASS:
   - Exhaustive pattern matching
   - Compiler ensures all events handled
   - No missing cases

2. CLEAR NAMING:
   - Events are actions/intentions
   - Past tense or imperative
   - Self-documenting

3. IMMUTABLE:
   - All events are const
   - Equatable for comparison
   - No state mutation

4. SINGLE RESPONSIBILITY:
   - Each event does ONE thing
   - Clear what data it carries
   - Easy to test

5. PROPS OVERRIDE:
   - Events with same data are equal
   - BLoC can deduplicate
   - Testability improved

6. FUTURE-READY:
   - Filter events prepared
   - Easy to add new events
   - No breaking changes

USAGE IN UI:
-----------
// HomeScreen
context.read<MatchBloc>().add(const LoadMatches());

// AddMatchScreen
final match = Match(...);
context.read<MatchBloc>().add(AddMatch(match));

// GameStatsScreen
context.read<MatchBloc>().add(LoadMatchesByGame('valorant'));

// Delete confirmation dialog
context.read<MatchBloc>().add(DeleteMatch(matchId));

BLOC RECEIVES:
-------------
Events come in via add() method
BLoC processes them one by one
Each event triggers specific logic
Results in state emission
*/