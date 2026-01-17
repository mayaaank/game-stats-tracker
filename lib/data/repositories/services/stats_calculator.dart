// ============================================================================
// FILE: lib/data/repositories/services/stats_calculator.dart
// PURPOSE: Pure calculation logic for statistics
// RULE: No storage. No side effects. Input matches → Output stats. That's it.
// ============================================================================

import '../../../models/match.dart';
import '../../../models/normalized/normalized_stat.dart';
import '../../../models/derived/performance_summary.dart';

/// Pure statistics calculator
/// Takes matches, returns calculated stats
/// No state. No side effects. Pure functions only.
class StatsCalculator {
  // ============================================================================
  // SINGLE GAME STATISTICS
  // ============================================================================

  /// Calculate statistics for a single game
  /// Takes all matches for one game, returns NormalizedStat
  static NormalizedStat calculateGameStats({
    required String gameId,
    required List<Match> matches,
  }) {
    // Filter matches for this game only
    final gameMatches = matches.where((m) => m.gameId == gameId).toList();

    if (gameMatches.isEmpty) {
      return NormalizedStat.empty(gameId);
    }

    // Sort by date (oldest first for streak calculation)
    gameMatches.sort((a, b) => a.date.compareTo(b.date));

    // Basic counts
    final totalMatches = gameMatches.length;
    final wins = gameMatches.where((m) => m.isWin).length;
    final losses = totalMatches - wins;
    final winRate = (wins / totalMatches) * 100.0;

    // Streaks
    final streaks = _calculateStreaks(gameMatches);

    // Recent form (last 10 matches)
    final recentWinRate = _calculateRecentWinRate(gameMatches, 10);

    // Most played mode
    final mostPlayedMode = _findMostPlayedMode(gameMatches);

    return NormalizedStat(
      gameId: gameId,
      totalMatches: totalMatches,
      wins: wins,
      losses: losses,
      winRate: winRate,
      averageScore: null, // Calculated separately if needed
      kdRatio: null, // Game-specific, calculated separately
      recentWinRate: recentWinRate,
      longestWinStreak: streaks.longestWin,
      longestLossStreak: streaks.longestLoss,
      currentStreak: streaks.current,
      mostPlayedMode: mostPlayedMode,
      calculatedAt: DateTime.now(),
    );
  }

  // ============================================================================
  // OVERALL PERFORMANCE SUMMARY
  // ============================================================================

  /// Calculate overall performance across all games
  /// Takes all matches, returns PerformanceSummary
  static PerformanceSummary calculateOverallPerformance({
    required List<Match> allMatches,
    required Map<String, List<Match>> matchesByGame,
  }) {
    if (allMatches.isEmpty) {
      return PerformanceSummary.empty();
    }

    // Calculate stats for each game
    final gameStats = matchesByGame.entries.map((entry) {
      return calculateGameStats(
        gameId: entry.key,
        matches: entry.value,
      );
    }).toList();

    // Time-based filtering
    final matchesToday = _countMatchesToday(allMatches);
    final matchesThisWeek = _countMatchesThisWeek(allMatches);

    // Recent form across all games
    final recentForm = _calculateRecentWinRate(allMatches, 20);

    // Use factory to construct summary
    return PerformanceSummary.fromStats(
      gameStats: gameStats,
      matchesToday: matchesToday,
      matchesThisWeek: matchesThisWeek,
      recentForm: recentForm,
    );
  }

  // ============================================================================
  // STREAK CALCULATION
  // ============================================================================

  static ({int longestWin, int longestLoss, int current}) _calculateStreaks(
      List<Match> matches,
      ) {
    if (matches.isEmpty) {
      return (longestWin: 0, longestLoss: 0, current: 0);
    }

    int currentStreak = 0;
    int longestWinStreak = 0;
    int longestLossStreak = 0;

    bool? lastWasWin;

    for (final match in matches) {
      if (lastWasWin == null) {
        // First match
        currentStreak = match.isWin ? 1 : -1;
        lastWasWin = match.isWin;
      } else if (match.isWin == lastWasWin) {
        // Streak continues
        currentStreak = match.isWin
            ? currentStreak + 1
            : currentStreak - 1;
      } else {
        // Streak breaks
        if (lastWasWin) {
          longestWinStreak = currentStreak > longestWinStreak
              ? currentStreak
              : longestWinStreak;
        } else {
          final lossStreak = currentStreak.abs();
          longestLossStreak = lossStreak > longestLossStreak
              ? lossStreak
              : longestLossStreak;
        }
        currentStreak = match.isWin ? 1 : -1;
        lastWasWin = match.isWin;
      }
    }

    // Check final streak
    if (lastWasWin!) {
      longestWinStreak = currentStreak > longestWinStreak
          ? currentStreak
          : longestWinStreak;
    } else {
      final lossStreak = currentStreak.abs();
      longestLossStreak = lossStreak > longestLossStreak
          ? lossStreak
          : longestLossStreak;
    }

    return (
    longestWin: longestWinStreak,
    longestLoss: longestLossStreak,
    current: currentStreak,
    );
  }

  // ============================================================================
  // RECENT FORM CALCULATION
  // ============================================================================

  static double? _calculateRecentWinRate(List<Match> matches, int count) {
    if (matches.isEmpty) return null;

    final recentMatches = matches.length > count
        ? matches.sublist(matches.length - count)
        : matches;

    final recentWins = recentMatches.where((m) => m.isWin).length;
    return (recentWins / recentMatches.length) * 100.0;
  }

  // ============================================================================
  // MODE ANALYSIS
  // ============================================================================

  static String? _findMostPlayedMode(List<Match> matches) {
    if (matches.isEmpty) return null;

    final modeCounts = <String, int>{};

    for (final match in matches) {
      modeCounts[match.mode] = (modeCounts[match.mode] ?? 0) + 1;
    }

    // Find mode with highest count
    String? mostPlayed;
    int maxCount = 0;

    modeCounts.forEach((mode, count) {
      if (count > maxCount) {
        maxCount = count;
        mostPlayed = mode;
      }
    });

    return mostPlayed;
  }

  // ============================================================================
  // TIME-BASED FILTERING
  // ============================================================================

  static int _countMatchesToday(List<Match> matches) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return matches.where((match) {
      final matchDate = DateTime(
        match.date.year,
        match.date.month,
        match.date.day,
      );
      return matchDate.isAtSameMomentAs(today);
    }).length;
  }

  static int _countMatchesThisWeek(List<Match> matches) {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekStartDate = DateTime(
      weekStart.year,
      weekStart.month,
      weekStart.day,
    );

    return matches.where((match) {
      return match.date.isAfter(weekStartDate) ||
          match.date.isAtSameMomentAs(weekStartDate);
    }).length;
  }

  // ============================================================================
  // ADVANCED CALCULATIONS (Game-Specific)
  // ============================================================================

  /// Calculate K/D ratio for shooter games
  /// Requires score format like "25-15-10" (kills-deaths-assists)
  static double? calculateKDRatio(List<Match> matches) {
    int totalKills = 0;
    int totalDeaths = 0;

    for (final match in matches) {
      final parts = match.score.split('-');
      if (parts.length >= 2) {
        totalKills += int.tryParse(parts[0]) ?? 0;
        totalDeaths += int.tryParse(parts[1]) ?? 0;
      }
    }

    if (totalDeaths == 0) return null;
    return totalKills / totalDeaths;
  }

  /// Calculate average placement for Battle Royale games
  /// Requires score format like "5" (placement rank)
  static double? calculateAveragePlacement(List<Match> matches) {
    int totalPlacement = 0;
    int validMatches = 0;

    for (final match in matches) {
      final placement = int.tryParse(match.score);
      if (placement != null) {
        totalPlacement += placement;
        validMatches++;
      }
    }

    if (validMatches == 0) return null;
    return totalPlacement / validMatches;
  }

  /// Calculate win rate by game mode
  static Map<String, double> calculateWinRateByMode(List<Match> matches) {
    final modeStats = <String, ({int wins, int total})>{};

    for (final match in matches) {
      final current = modeStats[match.mode] ?? (wins: 0, total: 0);
      modeStats[match.mode] = (
      wins: current.wins + (match.isWin ? 1 : 0),
      total: current.total + 1,
      );
    }

    return modeStats.map((mode, stats) {
      final winRate = (stats.wins / stats.total) * 100.0;
      return MapEntry(mode, winRate);
    });
  }

  /// Calculate performance trend
  /// Returns list of win rates for time periods
  static List<double> calculateTrend(List<Match> matches, int periods) {
    if (matches.isEmpty || periods <= 0) return [];

    final sortedMatches = List<Match>.from(matches)
      ..sort((a, b) => a.date.compareTo(b.date));

    final matchesPerPeriod = (sortedMatches.length / periods).ceil();
    final trends = <double>[];

    for (int i = 0; i < periods; i++) {
      final start = i * matchesPerPeriod;
      final end = ((i + 1) * matchesPerPeriod).clamp(0, sortedMatches.length);

      if (start >= sortedMatches.length) break;

      final periodMatches = sortedMatches.sublist(start, end);
      final wins = periodMatches.where((m) => m.isWin).length;
      final winRate = (wins / periodMatches.length) * 100.0;

      trends.add(winRate);
    }

    return trends;
  }
}

// ============================================================================
// WHY THIS STRUCTURE?
// ============================================================================
/*
1. PURE FUNCTIONS:
   - No state
   - No side effects
   - Same input = same output
   - Easy to test

2. STATIC METHODS:
   - No need to instantiate
   - Clear that it's just calculations
   - Can be called from anywhere

3. SEPARATION OF CONCERNS:
   - Calculations separate from storage
   - Calculations separate from UI
   - Calculations separate from state management

4. EXTENSIBILITY:
   - Easy to add new calculations
   - Game-specific methods clearly separated
   - Can be specialized per game type

5. PERFORMANCE:
   - Calculations run only when needed
   - No caching complexity
   - Results can be cached by caller if needed

6. TESTABILITY:
   - Each function independently testable
   - No mocking needed
   - Clear inputs and outputs

USAGE EXAMPLE:
-------------
// In repository or bloc
final matches = await repository.getMatchesByGame('valorant');
final stats = StatsCalculator.calculateGameStats(
  gameId: 'valorant',
  matches: matches,
);

// Stats are fresh, calculated on demand
// No storage, no state, just pure calculation
*/