// ============================================================================
// FILE: lib/bloc/match/match_bloc.dart
// PURPOSE: Orchestrate match business logic - Events → Repository → States
// RULE: No UI code. No storage code. Just orchestration.
// ============================================================================
import '../../core/exceptions/match_exceptions.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/match_repository.dart';
import '../../data/repositories/services/stats_calculator.dart';
import '../../models/match.dart';
import '../../models/normalized/normalized_stat.dart';
import '../../models/derived/performance_summary.dart';
import 'match_event.dart';
import 'match_state.dart';

/// Match BLoC - Handles all match-related business logic
/// Events come in → Repository does work → States go out
class MatchBloc extends Bloc<MatchEvent, MatchState> {
  final MatchRepository _repository;

  MatchBloc({
    required MatchRepository repository,
  })  : _repository = repository,
        super(const MatchInitial()) {
    // Register event handlers
    on<LoadMatches>(_onLoadMatches);
    on<LoadMatchesByGame>(_onLoadMatchesByGame);
    on<RefreshMatches>(_onRefreshMatches);
    on<AddMatch>(_onAddMatch);
    on<AddMultipleMatches>(_onAddMultipleMatches);
    on<UpdateMatch>(_onUpdateMatch);
    on<DeleteMatch>(_onDeleteMatch);
    on<DeleteMatchesByGame>(_onDeleteMatchesByGame);
    on<ClearAllMatches>(_onClearAllMatches);
    on<FilterMatchesByDateRange>(_onFilterByDateRange);
    on<FilterMatchesByResult>(_onFilterByResult);
    on<FilterMatchesByMode>(_onFilterByMode);
    on<SearchMatches>(_onSearchMatches);
    on<ClearFilters>(_onClearFilters);
  }

  // ============================================================================
  // READ OPERATIONS
  // ============================================================================

  /// Load all matches
  Future<void> _onLoadMatches(
      LoadMatches event,
      Emitter<MatchState> emit,
      ) async {
    try {
      emit(const MatchLoading());

      // Get matches from repository
      final matches = await _repository.getMatches();

      // Calculate stats
      final statsData = await _calculateStats(matches);

      emit(MatchLoaded(
        matches: matches,
        gameStats: statsData.gameStats,
        summary: statsData.summary,
      ));
    } catch (e, stackTrace) {
      emit(MatchError(
        message: 'Failed to load matches: ${e.toString()}',
        type: _determineErrorType(e),
        stackTrace: stackTrace,
      ));
    }
  }

  /// Load matches for specific game
  Future<void> _onLoadMatchesByGame(
      LoadMatchesByGame event,
      Emitter<MatchState> emit,
      ) async {
    try {
      emit(const MatchLoading());

      // Get all matches (needed for stats calculation)
      final allMatches = await _repository.getMatches();

      // Calculate stats
      final statsData = await _calculateStats(allMatches);

      emit(MatchLoaded(
        matches: allMatches,
        gameStats: statsData.gameStats,
        summary: statsData.summary,
      ));
    } catch (e, stackTrace) {
      emit(MatchError(
        message: 'Failed to load matches for game: ${e.toString()}',
        type: _determineErrorType(e),
        stackTrace: stackTrace,
      ));
    }
  }

  /// Refresh matches (pull-to-refresh)
  Future<void> _onRefreshMatches(
      RefreshMatches event,
      Emitter<MatchState> emit,
      ) async {
    // Same as LoadMatches but could include API sync later
    await _onLoadMatches(const LoadMatches(), emit);
  }

  // ============================================================================
  // CREATE OPERATIONS
  // ============================================================================

  /// Add new match
  Future<void> _onAddMatch(
      AddMatch event,
      Emitter<MatchState> emit,
      ) async {
    try {
      emit(const MatchLoading());

      // Save match via repository
      final addedMatch = await _repository.addMatch(event.match);

      // Reload all data
      final allMatches = await _repository.getMatches();
      final statsData = await _calculateStats(allMatches);

      // Emit success state (transient)
      emit(MatchAdded(
        addedMatch: addedMatch,
        allMatches: allMatches,
        gameStats: statsData.gameStats,
        summary: statsData.summary,
      ));

      // Auto-transition to loaded state
      emit(MatchLoaded(
        matches: allMatches,
        gameStats: statsData.gameStats,
        summary: statsData.summary,
      ));
    } on DuplicateMatchException catch (e) {
      emit(MatchError(
        message: e.message,
        type: MatchErrorType.duplicate,
      ));
    } catch (e, stackTrace) {
      emit(MatchError(
        message: 'Failed to add match: ${e.toString()}',
        type: _determineErrorType(e),
        stackTrace: stackTrace,
      ));
    }
  }

  /// Add multiple matches (bulk import)
  Future<void> _onAddMultipleMatches(
      AddMultipleMatches event,
      Emitter<MatchState> emit,
      ) async {
    try {
      emit(const MatchLoading());

      // Add all matches
      await _repository.addMatches(event.matches);

      // Reload all data
      final allMatches = await _repository.getMatches();
      final statsData = await _calculateStats(allMatches);

      emit(MatchLoaded(
        matches: allMatches,
        gameStats: statsData.gameStats,
        summary: statsData.summary,
      ));
    } catch (e, stackTrace) {
      emit(MatchError(
        message: 'Failed to add matches: ${e.toString()}',
        type: _determineErrorType(e),
        stackTrace: stackTrace,
      ));
    }
  }

  // ============================================================================
  // UPDATE OPERATION
  // ============================================================================

  /// Update existing match
  Future<void> _onUpdateMatch(
      UpdateMatch event,
      Emitter<MatchState> emit,
      ) async {
    try {
      emit(const MatchLoading());

      // Update via repository
      final updatedMatch = await _repository.updateMatch(event.match);

      // Reload all data
      final allMatches = await _repository.getMatches();
      final statsData = await _calculateStats(allMatches);

      // Emit success state (transient)
      emit(MatchUpdated(
        updatedMatch: updatedMatch,
        allMatches: allMatches,
        gameStats: statsData.gameStats,
        summary: statsData.summary,
      ));

      // Auto-transition to loaded state
      emit(MatchLoaded(
        matches: allMatches,
        gameStats: statsData.gameStats,
        summary: statsData.summary,
      ));
    } on MatchNotFoundException catch (e) {
      emit(MatchError(
        message: e.message,
        type: MatchErrorType.notFound,
      ));
    } catch (e, stackTrace) {
      emit(MatchError(
        message: 'Failed to update match: ${e.toString()}',
        type: _determineErrorType(e),
        stackTrace: stackTrace,
      ));
    }
  }

  // ============================================================================
  // DELETE OPERATIONS
  // ============================================================================

  /// Delete single match
  Future<void> _onDeleteMatch(
      DeleteMatch event,
      Emitter<MatchState> emit,
      ) async {
    try {
      emit(const MatchLoading());

      // Delete via repository
      await _repository.deleteMatch(event.matchId);

      // Reload all data
      final allMatches = await _repository.getMatches();
      final statsData = await _calculateStats(allMatches);

      // Emit success state (transient)
      emit(MatchDeleted(
        deletedMatchId: event.matchId,
        allMatches: allMatches,
        gameStats: statsData.gameStats,
        summary: statsData.summary,
      ));

      // Auto-transition to loaded state
      emit(MatchLoaded(
        matches: allMatches,
        gameStats: statsData.gameStats,
        summary: statsData.summary,
      ));
    } on MatchNotFoundException catch (e) {
      emit(MatchError(
        message: e.message,
        type: MatchErrorType.notFound,
      ));
    } catch (e, stackTrace) {
      emit(MatchError(
        message: 'Failed to delete match: ${e.toString()}',
        type: _determineErrorType(e),
        stackTrace: stackTrace,
      ));
    }
  }

  /// Delete all matches for a game
  Future<void> _onDeleteMatchesByGame(
      DeleteMatchesByGame event,
      Emitter<MatchState> emit,
      ) async {
    try {
      emit(const MatchLoading());

      await _repository.deleteMatchesByGame(event.gameId);

      // Reload all data
      final allMatches = await _repository.getMatches();
      final statsData = await _calculateStats(allMatches);

      emit(MatchLoaded(
        matches: allMatches,
        gameStats: statsData.gameStats,
        summary: statsData.summary,
      ));
    } catch (e, stackTrace) {
      emit(MatchError(
        message: 'Failed to delete matches for game: ${e.toString()}',
        type: _determineErrorType(e),
        stackTrace: stackTrace,
      ));
    }
  }

  /// Clear all matches
  Future<void> _onClearAllMatches(
      ClearAllMatches event,
      Emitter<MatchState> emit,
      ) async {
    try {
      emit(const MatchLoading());

      await _repository.clearAllMatches();

      // Empty state
      emit( MatchLoaded(
        matches: const [],
        gameStats:const {},
        summary: PerformanceSummary.empty(),
      ));
    } catch (e, stackTrace) {
      emit(MatchError(
        message: 'Failed to clear all matches: ${e.toString()}',
        type: _determineErrorType(e),
        stackTrace: stackTrace,
      ));
    }
  }

  // ============================================================================
  // FILTER OPERATIONS
  // ============================================================================

  Future<void> _onFilterByDateRange(
      FilterMatchesByDateRange event,
      Emitter<MatchState> emit,
      ) async {
    await _applyFilters(
      emit,
      MatchFilters(
        startDate: event.startDate,
        endDate: event.endDate,
      ),
    );
  }

  Future<void> _onFilterByResult(
      FilterMatchesByResult event,
      Emitter<MatchState> emit,
      ) async {
    await _applyFilters(
      emit,
      MatchFilters(isWin: event.isWin),
    );
  }

  Future<void> _onFilterByMode(
      FilterMatchesByMode event,
      Emitter<MatchState> emit,
      ) async {
    await _applyFilters(
      emit,
      MatchFilters(mode: event.mode),
    );
  }

  Future<void> _onSearchMatches(
      SearchMatches event,
      Emitter<MatchState> emit,
      ) async {
    await _applyFilters(
      emit,
      MatchFilters(searchQuery: event.query),
    );
  }

  Future<void> _onClearFilters(
      ClearFilters event,
      Emitter<MatchState> emit,
      ) async {
    // Reload without filters
    await _onLoadMatches(const LoadMatches(), emit);
  }

  Future<void> _applyFilters(
      Emitter<MatchState> emit,
      MatchFilters filters,
      ) async {
    try {
      final allMatches = await _repository.getMatches();
      final filteredMatches = filters.apply(allMatches);
      final statsData = await _calculateStats(filteredMatches);

      emit(MatchLoaded(
        matches: filteredMatches,
        gameStats: statsData.gameStats,
        summary: statsData.summary,
        filters: filters,
      ));
    } catch (e, stackTrace) {
      emit(MatchError(
        message: 'Failed to apply filters: ${e.toString()}',
        type: _determineErrorType(e),
        stackTrace: stackTrace,
      ));
    }
  }

  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  /// Calculate all statistics from matches
  Future<({
  Map<String, NormalizedStat> gameStats,
  PerformanceSummary summary,
  })> _calculateStats(List<Match> matches) async {
    // Group matches by game
    final matchesByGame = <String, List<Match>>{};
    for (final match in matches) {
      matchesByGame.putIfAbsent(match.gameId, () => []).add(match);
    }

    // Calculate stats for each game
    final gameStats = <String, NormalizedStat>{};
    for (final entry in matchesByGame.entries) {
      gameStats[entry.key] = StatsCalculator.calculateGameStats(
        gameId: entry.key,
        matches: entry.value,
      );
    }

    // Calculate overall summary
    final summary = StatsCalculator.calculateOverallPerformance(
      allMatches: matches,
      matchesByGame: matchesByGame,
    );

    return (gameStats: gameStats, summary: summary);
  }

  /// Determine error type from exception
  MatchErrorType _determineErrorType(dynamic error) {
    if (error is MatchNotFoundException) {
      return MatchErrorType.notFound;
    } else if (error is DuplicateMatchException) {
      return MatchErrorType.duplicate;q
    } else if (error is RepositoryException) {
      return MatchErrorType.storage;
    } else {
      return MatchErrorType.unknown;
    }
  }
}

// ============================================================================
// WHY THIS STRUCTURE?
// ============================================================================
/*
1. CLEAR ORCHESTRATION:
   - Event comes in
   - Repository called
   - Stats calculated
   - State emitted
   - No complex logic here

2. SEPARATION OF CONCERNS:
   - BLoC doesn't know about storage
   - BLoC doesn't know about UI
   - BLoC just coordinates

3. ERROR HANDLING:
   - Catches all exceptions
   - Converts to typed errors
   - Emits error state with context

4. STATS CALCULATION:
   - Always fresh
   - Calculated after every change
   - Single source of truth

5. TRANSIENT STATES:
   - Success states for feedback
   - Auto-transition to stable state
   - UI can show messages

6. FILTER SUPPORT:
   - Filters applied in-memory
   - Fast filtering
   - Easy to extend

DEPENDENCY INJECTION:
--------------------
// In main.dart or app setup
BlocProvider(
  create: (context) => MatchBloc(
    repository: MatchRepository(
      localDataSource: MatchLocalDataSourceImpl(),
    ),
  )..add(const LoadMatches()), // Auto-load on start
  child: MyApp(),
)

UI USAGE:
--------
// Dispatch events
context.read<MatchBloc>().add(const LoadMatches());
context.read<MatchBloc>().add(AddMatch(newMatch));

// Listen to states
BlocBuilder<MatchBloc, MatchState>(
  builder: (context, state) {
    // Handle different states
  },
)
*/