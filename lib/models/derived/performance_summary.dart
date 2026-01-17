// ============================================================================
// FILE: lib/models/derived/performance_summary.dart
// PURPOSE: High-level performance overview across all games
// RULE: Derived data. Never stored. Calculated from NormalizedStats.
// ============================================================================

import 'package:equatable/equatable.dart';
import '../normalized/normalized_stat.dart';

/// Overall performance summary across all games
/// This is what shows on HomeScreen or profile overview
/// Aggregates data from multiple games
class PerformanceSummary extends Equatable {
  /// Total matches across ALL game
  final int totalMatches;

  /// Total wins across ALL games
  final int totalWins;

  /// Total losses across ALL games
  final int totalLosses;

  /// Overall win rate across all games
  final double overallWinRate;

  /// Number of games being tracked
  final int gamesTracked;

  /// Best performing game (by win rate)
  final String? bestGame;

  /// Best game's win rate
  final double? bestGameWinRate;

  /// Worst performing game (by win rate)
  final String? worstGame;

  /// Worst game's win rate
  final double? worstGameWinRate;

  /// Most played game
  final String? mostPlayedGame;

  /// Match count for most played game
  final int? mostPlayedGameMatches;

  /// Total matches played today
  final int matchesToday;

  /// Total matches played this week
  final int matchesThisWeek;

  /// Recent form (win rate in last 20 matches across all games)
  final double? recentForm;

  /// Is user improving? (comparing recent vs overall)
  final bool? isImproving;

  /// When summary was calculated
  final DateTime calculatedAt;

  const PerformanceSummary({
    required this.totalMatches,
    required this.totalWins,
    required this.totalLosses,
    required this.overallWinRate,
    required this.gamesTracked,
    this.bestGame,
    this.bestGameWinRate,
    this.worstGame,
    this.worstGameWinRate,
    this.mostPlayedGame,
    this.mostPlayedGameMatches,
    required this.matchesToday,
    required this.matchesThisWeek,
    this.recentForm,
    this.isImproving,
    required this.calculatedAt,
  });

  // ============================================================================
  // CONVENIENCE GETTERS
  // ============================================================================

  /// Has user played any matches?
  bool get hasMatches => totalMatches > 0;

  /// Win rate as decimal (0-1) for progress bars
  double get winRateDecimal => overallWinRate / 100.0;

  /// Is user performing well overall? (arbitrary threshold)
  bool get isPerformingWell => overallWinRate >= 50.0;

  /// Total games with matches
  int get activeGames => gamesTracked;

  // ============================================================================
  // FACTORY: EMPTY STATE
  // ============================================================================

  /// Create empty summary (no data yet)
  factory PerformanceSummary.empty() {
    return PerformanceSummary(
      totalMatches: 0,
      totalWins: 0,
      totalLosses: 0,
      overallWinRate: 0.0,
      gamesTracked: 0,
      bestGame: null,
      bestGameWinRate: null,
      worstGame: null,
      worstGameWinRate: null,
      mostPlayedGame: null,
      mostPlayedGameMatches: null,
      matchesToday: 0,
      matchesThisWeek: 0,
      recentForm: null,
      isImproving: null,
      calculatedAt: DateTime.now(),
    );
  }

  // ============================================================================
  // FACTORY: FROM NORMALIZED STATS
  // ============================================================================

  /// Calculate summary from individual game stats
  /// This is where aggregation logic lives
  factory PerformanceSummary.fromStats({
    required List<NormalizedStat> gameStats,
    required int matchesToday,
    required int matchesThisWeek,
    double? recentForm,
  }) {
    if (gameStats.isEmpty) {
      return PerformanceSummary.empty();
    }

    // Aggregate totals
    final totalMatches = gameStats.fold<int>(
      0,
          (sum, stat) => sum + stat.totalMatches,
    );

    final totalWins = gameStats.fold<int>(
      0,
          (sum, stat) => sum + stat.wins,
    );

    final totalLosses = gameStats.fold<int>(
      0,
          (sum, stat) => sum + stat.losses,
    );

    final overallWinRate = totalMatches > 0
        ? (totalWins / totalMatches) * 100.0
        : 0.0;

    // Find best/worst games
    final sortedByWinRate = List<NormalizedStat>.from(gameStats)
      ..sort((a, b) => b.winRate.compareTo(a.winRate));

    final best = sortedByWinRate.first;
    final worst = sortedByWinRate.last;

    // Find most played game
    final sortedByMatches = List<NormalizedStat>.from(gameStats)
      ..sort((a, b) => b.totalMatches.compareTo(a.totalMatches));

    final mostPlayed = sortedByMatches.first;

    // Calculate if improving
    final isImproving = recentForm != null
        ? recentForm > overallWinRate
        : null;

    return PerformanceSummary(
      totalMatches: totalMatches,
      totalWins: totalWins,
      totalLosses: totalLosses,
      overallWinRate: overallWinRate,
      gamesTracked: gameStats.length,
      bestGame: best.gameId,
      bestGameWinRate: best.winRate,
      worstGame: worst.gameId,
      worstGameWinRate: worst.winRate,
      mostPlayedGame: mostPlayed.gameId,
      mostPlayedGameMatches: mostPlayed.totalMatches,
      matchesToday: matchesToday,
      matchesThisWeek: matchesThisWeek,
      recentForm: recentForm,
      isImproving: isImproving,
      calculatedAt: DateTime.now(),
    );
  }

  // ============================================================================
  // COPY WITH
  // ============================================================================

  PerformanceSummary copyWith({
    int? totalMatches,
    int? totalWins,
    int? totalLosses,
    double? overallWinRate,
    int? gamesTracked,
    String? bestGame,
    double? bestGameWinRate,
    String? worstGame,
    double? worstGameWinRate,
    String? mostPlayedGame,
    int? mostPlayedGameMatches,
    int? matchesToday,
    int? matchesThisWeek,
    double? recentForm,
    bool? isImproving,
    DateTime? calculatedAt,
  }) {
    return PerformanceSummary(
      totalMatches: totalMatches ?? this.totalMatches,
      totalWins: totalWins ?? this.totalWins,
      totalLosses: totalLosses ?? this.totalLosses,
      overallWinRate: overallWinRate ?? this.overallWinRate,
      gamesTracked: gamesTracked ?? this.gamesTracked,
      bestGame: bestGame ?? this.bestGame,
      bestGameWinRate: bestGameWinRate ?? this.bestGameWinRate,
      worstGame: worstGame ?? this.worstGame,
      worstGameWinRate: worstGameWinRate ?? this.worstGameWinRate,
      mostPlayedGame: mostPlayedGame ?? this.mostPlayedGame,
      mostPlayedGameMatches: mostPlayedGameMatches ?? this.mostPlayedGameMatches,
      matchesToday: matchesToday ?? this.matchesToday,
      matchesThisWeek: matchesThisWeek ?? this.matchesThisWeek,
      recentForm: recentForm ?? this.recentForm,
      isImproving: isImproving ?? this.isImproving,
      calculatedAt: calculatedAt ?? this.calculatedAt,
    );
  }

  // ============================================================================
  // EQUALITY
  // ============================================================================

  @override
  List<Object?> get props => [
    totalMatches,
    totalWins,
    totalLosses,
    overallWinRate,
    gamesTracked,
    bestGame,
    bestGameWinRate,
    worstGame,
    worstGameWinRate,
    mostPlayedGame,
    mostPlayedGameMatches,
    matchesToday,
    matchesThisWeek,
    recentForm,
    isImproving,
    calculatedAt,
  ];

  @override
  bool get stringify => true;

  // ============================================================================
  // JSON (for debugging only)
  // ============================================================================

  Map<String, dynamic> toJson() {
    return {
      'totalMatches': totalMatches,
      'totalWins': totalWins,
      'totalLosses': totalLosses,
      'overallWinRate': overallWinRate,
      'gamesTracked': gamesTracked,
      'bestGame': bestGame,
      'bestGameWinRate': bestGameWinRate,
      'worstGame': worstGame,
      'worstGameWinRate': worstGameWinRate,
      'mostPlayedGame': mostPlayedGame,
      'mostPlayedGameMatches': mostPlayedGameMatches,
      'matchesToday': matchesToday,
      'matchesThisWeek': matchesThisWeek,
      'recentForm': recentForm,
      'isImproving': isImproving,
      'calculatedAt': calculatedAt.toIso8601String(),
    };
  }
}

// ============================================================================
// WHY THIS STRUCTURE?
// ============================================================================
/*
1. AGGREGATION LAYER:
   - Combines data from multiple NormalizedStats
   - Gives bird's-eye view of performance
   - Perfect for HomeScreen overview

2. BUSINESS INSIGHTS:
   - Best/worst games
   - Most played
   - Improvement trends
   - Recent activity

3. CALCULATED ON DEMAND:
   - Never stored
   - Always fresh
   - Derived from source of truth

4. UI-READY:
   - All data pre-calculated
   - No complex logic in widgets
   - Clean separation of concerns

5. EXTENSIBLE:
   - Easy to add new insights
   - Nullable fields for optional metrics
   - Factory pattern for construction
*/