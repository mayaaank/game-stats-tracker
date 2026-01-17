// ============================================================================
// FILE: lib/models/normalized/normalized_stat.dart
// PURPOSE: Calculated statistics for UI display
// RULE: NEVER stored. Always derived from List<Match>. Ephemeral.
// ============================================================================

import 'package:equatable/equatable.dart';

/// Normalized statistics calculated from matches
/// These are pure calculations - no storage, always recomputed
/// Used for displaying stats in GameStatsScreen
class NormalizedStat extends Equatable {
  /// Game identifier these stats belong to
  final String gameId;

  /// Total number of matches played
  final int totalMatches;

  /// Total wins
  final int wins;

  /// Total losses
  final int losses;

  /// Win rate as percentage (0.0 - 100.0)
  final double winRate;

  /// Average score per match (if applicable)
  /// Some games don't have numeric scores
  final double? averageScore;

  /// Kill/Death ratio (if game tracks kills/deaths)
  final double? kdRatio;

  /// Recent form - win rate in last N matches
  final double? recentWinRate;

  /// Longest win streak
  final int longestWinStreak;

  /// Longest loss streak
  final int longestLossStreak;

  /// Current streak (positive = wins, negative = losses, 0 = no streak)
  final int currentStreak;

  /// Most played game mode
  final String? mostPlayedMode;

  /// When stats were last calculated (for caching/debugging)
  final DateTime calculatedAt;

  const NormalizedStat({
    required this.gameId,
    required this.totalMatches,
    required this.wins,
    required this.losses,
    required this.winRate,
    this.averageScore,
    this.kdRatio,
    this.recentWinRate,
    required this.longestWinStreak,
    required this.longestLossStreak,
    required this.currentStreak,
    this.mostPlayedMode,
    required this.calculatedAt,
  });

  // ============================================================================
  // CONVENIENCE GETTERS
  // ============================================================================

  /// Is user on a winning streak?
  bool get isWinStreak => currentStreak > 0;

  /// Is user on a losing streak?
  bool get isLossStreak => currentStreak < 0;

  /// Absolute value of current streak
  int get streakLength => currentStreak.abs();

  /// Win rate as 0-1 (for progress indicators)
  double get winRateDecimal => winRate / 100.0;

  /// Loss rate as percentage
  double get lossRate => 100.0 - winRate;

  // ============================================================================
  // FACTORY: EMPTY STATE
  // ============================================================================

  /// Create empty stats (no matches played yet)
  factory NormalizedStat.empty(String gameId) {
    return NormalizedStat(
      gameId: gameId,
      totalMatches: 0,
      wins: 0,
      losses: 0,
      winRate: 0.0,
      averageScore: null,
      kdRatio: null,
      recentWinRate: null,
      longestWinStreak: 0,
      longestLossStreak: 0,
      currentStreak: 0,
      mostPlayedMode: null,
      calculatedAt: DateTime.now(),
    );
  }

  // ============================================================================
  // COPY WITH
  // ============================================================================

  NormalizedStat copyWith({
    String? gameId,
    int? totalMatches,
    int? wins,
    int? losses,
    double? winRate,
    double? averageScore,
    double? kdRatio,
    double? recentWinRate,
    int? longestWinStreak,
    int? longestLossStreak,
    int? currentStreak,
    String? mostPlayedMode,
    DateTime? calculatedAt,
  }) {
    return NormalizedStat(
      gameId: gameId ?? this.gameId,
      totalMatches: totalMatches ?? this.totalMatches,
      wins: wins ?? this.wins,
      losses: losses ?? this.losses,
      winRate: winRate ?? this.winRate,
      averageScore: averageScore ?? this.averageScore,
      kdRatio: kdRatio ?? this.kdRatio,
      recentWinRate: recentWinRate ?? this.recentWinRate,
      longestWinStreak: longestWinStreak ?? this.longestWinStreak,
      longestLossStreak: longestLossStreak ?? this.longestLossStreak,
      currentStreak: currentStreak ?? this.currentStreak,
      mostPlayedMode: mostPlayedMode ?? this.mostPlayedMode,
      calculatedAt: calculatedAt ?? this.calculatedAt,
    );
  }

  // ============================================================================
  // EQUALITY
  // ============================================================================

  @override
  List<Object?> get props => [
    gameId,
    totalMatches,
    wins,
    losses,
    winRate,
    averageScore,
    kdRatio,
    recentWinRate,
    longestWinStreak,
    longestLossStreak,
    currentStreak,
    mostPlayedMode,
    calculatedAt,
  ];

  @override
  bool get stringify => true;

  // ============================================================================
  // JSON (for debugging/logging only - NOT for storage)
  // ============================================================================

  Map<String, dynamic> toJson() {
    return {
      'gameId': gameId,
      'totalMatches': totalMatches,
      'wins': wins,
      'losses': losses,
      'winRate': winRate,
      'averageScore': averageScore,
      'kdRatio': kdRatio,
      'recentWinRate': recentWinRate,
      'longestWinStreak': longestWinStreak,
      'longestLossStreak': longestLossStreak,
      'currentStreak': currentStreak,
      'mostPlayedMode': mostPlayedMode,
      'calculatedAt': calculatedAt.toIso8601String(),
    };
  }
}

// ============================================================================
// WHY THIS STRUCTURE?
// ============================================================================
/*
1. CLEAR PURPOSE:
   - Only exists for UI display
   - Never stored in database
   - Always recalculated from source matches

2. RICH DATA:
   - Everything UI needs in one place
   - No calculations in widgets
   - Clean separation: data vs presentation

3. FLEXIBILITY:
   - Easy to add new stats
   - Nullable fields for game-specific stats
   - Can evolve without breaking storage

4. PERFORMANCE:
   - Calculated once per state change
   - Cached until matches change
   - No repeated calculations in UI

5. TESTABILITY:
   - Pure data object
   - Easy to verify calculations
   - No side effects
*/