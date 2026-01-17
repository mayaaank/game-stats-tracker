// ============================================================================
// FILE: lib/bloc/match/match_state.dart
// PURPOSE: Define all possible states for match data
// RULE: States are snapshots. "System is in state X"
// ============================================================================

import 'package:equatable/equatable.dart';
import '../../models/match.dart';
import '../../models/normalized/normalized_stat.dart';
import '../../models/derived/performance_summary.dart';

/// Base class for all match states
/// States represent the current condition of match data
/// They flow one direction: BLoC → UI
sealed class MatchState extends Equatable {
  const MatchState();

  @override
  List<Object?> get props => [];
}

// ============================================================================
// INITIAL STATE
// ============================================================================

/// Initial state before any data is loaded
/// UI: Should show splash or placeholder
class MatchInitial extends MatchState {
  const MatchInitial();
}

// ============================================================================
// LOADING STATE
// ============================================================================

/// Data is being fetched/processed
/// UI: Should show loading indicator
class MatchLoading extends MatchState {
  const MatchLoading();
}

// ============================================================================
// SUCCESS STATES
// ============================================================================

/// Matches successfully loaded
/// This is the main state UI works with
class MatchLoaded extends MatchState {
  /// All matches (sorted by date, newest first)
  final List<Match> matches;

  /// Calculated statistics per game
  /// Key = gameId, Value = stats for that game
  final Map<String, NormalizedStat> gameStats;

  /// Overall performance summary
  final PerformanceSummary summary;

  /// Active filters (for filtered views)
  final MatchFilters? filters;

  const MatchLoaded({
    required this.matches,
    required this.gameStats,
    required this.summary,
    this.filters,
  });

  @override
  List<Object?> get props => [matches, gameStats, summary, filters];

  // ============================================================================
  // CONVENIENCE GETTERS
  // ============================================================================

  /// Check if any matches exist
  bool get hasMatches => matches.isNotEmpty;

  /// Get matches for specific game
  List<Match> getMatchesForGame(String gameId) {
    return matches.where((m) => m.gameId == gameId).toList();
  }

  /// Get stats for specific game
  NormalizedStat? getStatsForGame(String gameId) {
    return gameStats[gameId];
  }

  /// Check if filters are active
  bool get hasActiveFilters => filters != null && filters!.isActive;

  // ============================================================================
  // COPY WITH (for partial updates)
  // ============================================================================

  MatchLoaded copyWith({
    List<Match>? matches,
    Map<String, NormalizedStat>? gameStats,
    PerformanceSummary? summary,
    MatchFilters? filters,
  }) {
    return MatchLoaded(
      matches: matches ?? this.matches,
      gameStats: gameStats ?? this.gameStats,
      summary: summary ?? this.summary,
      filters: filters ?? this.filters,
    );
  }
}

// ============================================================================
// OPERATION SUCCESS STATES (Transient)
// ============================================================================

/// Match successfully added
/// UI: Can show success message, then transition to MatchLoaded
class MatchAdded extends MatchState {
  final Match addedMatch;
  final List<Match> allMatches;
  final Map<String, NormalizedStat> gameStats;
  final PerformanceSummary summary;

  const MatchAdded({
    required this.addedMatch,
    required this.allMatches,
    required this.gameStats,
    required this.summary,
  });

  @override
  List<Object?> get props => [addedMatch, allMatches, gameStats, summary];
}

/// Match successfully updated
/// UI: Can show success message, then transition to MatchLoaded
class MatchUpdated extends MatchState {
  final Match updatedMatch;
  final List<Match> allMatches;
  final Map<String, NormalizedStat> gameStats;
  final PerformanceSummary summary;

  const MatchUpdated({
    required this.updatedMatch,
    required this.allMatches,
    required this.gameStats,
    required this.summary,
  });

  @override
  List<Object?> get props => [updatedMatch, allMatches, gameStats, summary];
}

/// Match successfully deleted
/// UI: Can show success message, then transition to MatchLoaded
class MatchDeleted extends MatchState {
  final String deletedMatchId;
  final List<Match> allMatches;
  final Map<String, NormalizedStat> gameStats;
  final PerformanceSummary summary;

  const MatchDeleted({
    required this.deletedMatchId,
    required this.allMatches,
    required this.gameStats,
    required this.summary,
  });

  @override
  List<Object?> get props => [deletedMatchId, allMatches, gameStats, summary];
}

// ============================================================================
// ERROR STATE
// ============================================================================

/// Something went wrong
/// UI: Should show error message with retry option
class MatchError extends MatchState {
  final String message;
  final MatchErrorType type;
  final StackTrace? stackTrace;

  const MatchError({
    required this.message,
    required this.type,
    this.stackTrace,
  });

  @override
  List<Object?> get props => [message, type, stackTrace];
}

// ============================================================================
// ERROR TYPES
// ============================================================================

enum MatchErrorType {
  /// Network/API error
  network,

  /// Local storage error
  storage,

  /// Validation error (bad data)
  validation,

  /// Match not found
  notFound,

  /// Duplicate match
  duplicate,

  /// Unknown error
  unknown,
}

// ============================================================================
// FILTER MODEL
// ============================================================================

/// Active filters for match display
class MatchFilters extends Equatable {
  final DateTime? startDate;
  final DateTime? endDate;
  final bool? isWin; // null = all, true = wins, false = losses
  final String? mode; // null = all modes
  final String? searchQuery;

  const MatchFilters({
    this.startDate,
    this.endDate,
    this.isWin,
    this.mode,
    this.searchQuery,
  });

  /// Check if any filters are active
  bool get isActive =>
      startDate != null ||
          endDate != null ||
          isWin != null ||
          mode != null ||
          (searchQuery != null && searchQuery!.isNotEmpty);

  /// Apply filters to match list
  List<Match> apply(List<Match> matches) {
    var filtered = matches;

    // Date range filter
    if (startDate != null) {
      filtered = filtered.where((m) => m.date.isAfter(startDate!)).toList();
    }
    if (endDate != null) {
      filtered = filtered.where((m) => m.date.isBefore(endDate!)).toList();
    }

    // Result filter
    if (isWin != null) {
      filtered = filtered.where((m) => m.isWin == isWin).toList();
    }

    // Mode filter
    if (mode != null) {
      filtered = filtered.where((m) => m.mode == mode).toList();
    }

    // Search filter
    if (searchQuery != null && searchQuery!.isNotEmpty) {
      final query = searchQuery!.toLowerCase();
      filtered = filtered.where((m) {
        return m.mode.toLowerCase().contains(query) ||
            m.score.toLowerCase().contains(query);
      }).toList();
    }

    return filtered;
  }

  MatchFilters copyWith({
    DateTime? startDate,
    DateTime? endDate,
    bool? isWin,
    String? mode,
    String? searchQuery,
  }) {
    return MatchFilters(
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isWin: isWin ?? this.isWin,
      mode: mode ?? this.mode,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [startDate, endDate, isWin, mode, searchQuery];
}

// ============================================================================
// WHY THIS STRUCTURE?
// ============================================================================
/*
1. SEALED CLASS:
   - Exhaustive pattern matching in UI
   - Compiler ensures all states handled
   - Type-safe state management

2. RICH DATA:
   - MatchLoaded contains everything UI needs
   - No additional fetching required
   - Stats pre-calculated

3. TRANSIENT STATES:
   - MatchAdded/Updated/Deleted for feedback
   - Can auto-transition to MatchLoaded
   - UI can show success messages

4. ERROR HANDLING:
   - Typed errors for specific handling
   - Stack trace for debugging
   - User-friendly messages

5. FILTERS:
   - Encapsulated in separate class
   - Easy to extend
   - Clear when filters are active

6. IMMUTABILITY:
   - All states are const
   - copyWith for partial updates
   - Equatable for comparison

UI USAGE:
--------
BlocBuilder<MatchBloc, MatchState>(
  builder: (context, state) {
    return switch (state) {
      MatchInitial() => SplashScreen(),
      MatchLoading() => LoadingIndicator(),
      MatchLoaded() => MatchList(state.matches),
      MatchAdded() => SuccessSnackbar(then: MatchList()),
      MatchError() => ErrorScreen(state.message),
    };
  },
)

STATE TRANSITIONS:
-----------------
MatchInitial → MatchLoading → MatchLoaded
MatchLoaded → MatchLoading → MatchAdded → MatchLoaded
MatchLoaded → MatchLoading → MatchError
*/