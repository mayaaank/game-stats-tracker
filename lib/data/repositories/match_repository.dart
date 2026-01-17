// ============================================================================
// FILE: lib/data/repositories/match_repository.dart
// PURPOSE: Orchestrates data flow between datasources and business logic
// RULE: Single point of access for match data. Hides implementation details.
// ============================================================================

import '../../models/match.dart';
import '../datasources/local/match_local_datasource.dart';

/// Repository for match data operations
/// This is what BLoC talks to - BLoC never touches datasources directly
/// Handles business logic like merging local + remote data (future)
class MatchRepository {
  final MatchLocalDataSource _localDataSource;
  // Future: RemoteDataSource will be added here
  // final MatchRemoteDataSource _remoteDataSource;

  MatchRepository({
    required MatchLocalDataSource localDataSource,
  }) : _localDataSource = localDataSource;

  // ============================================================================
  // READ OPERATIONS
  // ============================================================================

  /// Get all matches
  /// Future: Will merge local + remote
  Future<List<Match>> getMatches() async {
    try {
      final matches = await _localDataSource.getMatches();

      // Sort by date (newest first)
      matches.sort((a, b) => b.date.compareTo(a.date));

      return matches;
    } catch (e) {
      throw RepositoryException('Failed to fetch matches: $e');
    }
  }

  /// Get matches for specific game
  Future<List<Match>> getMatchesByGame(String gameId) async {
    try {
      if (gameId.isEmpty) {
        throw RepositoryException('Game ID cannot be empty');
      }

      final matches = await _localDataSource.getMatchesByGame(gameId);

      // Sort by date (newest first)
      matches.sort((a, b) => b.date.compareTo(a.date));

      return matches;
    } catch (e) {
      throw RepositoryException('Failed to fetch matches for game $gameId: $e');
    }
  }

  /// Get single match by ID
  Future<Match?> getMatchById(String id) async {
    try {
      if (id.isEmpty) {
        throw RepositoryException('Match ID cannot be empty');
      }

      return await _localDataSource.getMatchById(id);
    } catch (e) {
      throw RepositoryException('Failed to fetch match $id: $e');
    }
  }

  /// Get recent matches (last N matches across all games)
  Future<List<Match>> getRecentMatches({int limit = 20}) async {
    try {
      final allMatches = await getMatches();

      // Already sorted by date in getMatches()
      return allMatches.take(limit).toList();
    } catch (e) {
      throw RepositoryException('Failed to fetch recent matches: $e');
    }
  }

  /// Get matches played today
  Future<List<Match>> getMatchesToday() async {
    try {
      final allMatches = await getMatches();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      return allMatches.where((match) {
        final matchDate = DateTime(
          match.date.year,
          match.date.month,
          match.date.day,
        );
        return matchDate.isAtSameMomentAs(today);
      }).toList();
    } catch (e) {
      throw RepositoryException('Failed to fetch today\'s matches: $e');
    }
  }

  /// Get matches played this week
  Future<List<Match>> getMatchesThisWeek() async {
    try {
      final allMatches = await getMatches();
      final now = DateTime.now();
      final weekStart = now.subtract(Duration(days: now.weekday - 1));
      final weekStartDate = DateTime(
        weekStart.year,
        weekStart.month,
        weekStart.day,
      );

      return allMatches.where((match) {
        return match.date.isAfter(weekStartDate) ||
            match.date.isAtSameMomentAs(weekStartDate);
      }).toList();
    } catch (e) {
      throw RepositoryException('Failed to fetch this week\'s matches: $e');
    }
  }

  /// Get total match count
  Future<int> getMatchCount() async {
    try {
      return await _localDataSource.getMatchCount();
    } catch (e) {
      throw RepositoryException('Failed to get match count: $e');
    }
  }

  // ============================================================================
  // CREATE OPERATION
  // ============================================================================

  /// Add new match
  /// Validates data before saving
  Future<Match> addMatch(Match match) async {
    try {
      // Validation
      _validateMatch(match);

      // Save to local storage
      await _localDataSource.addMatch(match);

      // Future: Sync to remote API if needed
      // await _remoteDataSource.syncMatch(match);

      return match;
    } on DuplicateMatchException {
      rethrow; // Let caller handle duplicate
    } catch (e) {
      throw RepositoryException('Failed to add match: $e');
    }
  }

  /// Add multiple matches (bulk operation)
  Future<List<Match>> addMatches(List<Match> matches) async {
    try {
      for (final match in matches) {
        _validateMatch(match);
        await _localDataSource.addMatch(match);
      }
      return matches;
    } catch (e) {
      throw RepositoryException('Failed to add matches: $e');
    }
  }

  // ============================================================================
  // UPDATE OPERATION
  // ============================================================================

  /// Update existing match
  Future<Match> updateMatch(Match match) async {
    try {
      _validateMatch(match);
      await _localDataSource.updateMatch(match);

      // Future: Sync to remote
      // await _remoteDataSource.updateMatch(match);

      return match;
    } on MatchNotFoundException {
      rethrow;
    } catch (e) {
      throw RepositoryException('Failed to update match: $e');
    }
  }

  // ============================================================================
  // DELETE OPERATIONS
  // ============================================================================

  /// Delete single match
  Future<void> deleteMatch(String id) async {
    try {
      if (id.isEmpty) {
        throw RepositoryException('Match ID cannot be empty');
      }

      await _localDataSource.deleteMatch(id);

      // Future: Delete from remote
      // await _remoteDataSource.deleteMatch(id);
    } on MatchNotFoundException {
      rethrow;
    } catch (e) {
      throw RepositoryException('Failed to delete match: $e');
    }
  }

  /// Delete all matches for a game
  Future<void> deleteMatchesByGame(String gameId) async {
    try {
      if (gameId.isEmpty) {
        throw RepositoryException('Game ID cannot be empty');
      }

      await _localDataSource.deleteMatchesByGame(gameId);

      // Future: Delete from remote
      // await _remoteDataSource.deleteMatchesByGame(gameId);
    } catch (e) {
      throw RepositoryException('Failed to delete matches for game: $e');
    }
  }

  /// Clear all matches (dangerous - use with caution)
  Future<void> clearAllMatches() async {
    try {
      await _localDataSource.clearAll();

      // Future: Clear remote
      // await _remoteDataSource.clearAll();
    } catch (e) {
      throw RepositoryException('Failed to clear all matches: $e');
    }
  }

  // ============================================================================
  // VALIDATION
  // ============================================================================

  void _validateMatch(Match match) {
    if (match.id.isEmpty) {
      throw RepositoryException('Match ID cannot be empty');
    }
    if (match.gameId.isEmpty) {
      throw RepositoryException('Game ID cannot be empty');
    }
    if (match.mode.isEmpty) {
      throw RepositoryException('Game mode cannot be empty');
    }
    if (match.score.isEmpty) {
      throw RepositoryException('Score cannot be empty');
    }
    if (match.date.isAfter(DateTime.now())) {
      throw RepositoryException('Match date cannot be in the future');
    }
  }

  // ============================================================================
  // STATISTICS HELPERS (derived data)
  // ============================================================================

  /// Get win/loss counts for a game
  Future<({int wins, int losses})> getGameRecord(String gameId) async {
    try {
      final matches = await getMatchesByGame(gameId);
      final wins = matches.where((m) => m.isWin).length;
      final losses = matches.where((m) => !m.isWin).length;

      return (wins: wins, losses: losses);
    } catch (e) {
      throw RepositoryException('Failed to get game record: $e');
    }
  }

  /// Get overall win rate across all games
  Future<double> getOverallWinRate() async {
    try {
      final matches = await getMatches();
      if (matches.isEmpty) return 0.0;

      final wins = matches.where((m) => m.isWin).length;
      return (wins / matches.length) * 100.0;
    } catch (e) {
      throw RepositoryException('Failed to calculate win rate: $e');
    }
  }
}

// ============================================================================
// CUSTOM EXCEPTION
// ============================================================================

/// General repository exception
class RepositoryException implements Exception {
  final String message;
  RepositoryException(this.message);

  @override
  String toString() => 'RepositoryException: $message';
}

// ============================================================================
// WHY THIS STRUCTURE?
// ============================================================================
/*
1. SINGLE RESPONSIBILITY:
   - Repository = data orchestration
   - Datasource = storage mechanism
   - Clear separation

2. BUSINESS LOGIC LOCATION:
   - Data validation here
   - Sorting here
   - Filtering here
   - Calculations delegated to StatsCalculator

3. FUTURE API INTEGRATION:
   - Add _remoteDataSource
   - Implement merge logic
   - Bloc doesn't change at all

4. ERROR HANDLING:
   - Catches datasource exceptions
   - Wraps in RepositoryException
   - Bloc gets consistent error interface

5. DERIVED DATA:
   - Helper methods for common queries
   - Reduces code duplication
   - Keeps logic in one place

6. VALIDATION:
   - Business rules enforced here
   - Prevents invalid data entering system
   - Clear error messages

FUTURE ENHANCEMENTS:
-------------------
- Cache frequently accessed data
- Implement offline-first sync
- Add conflict resolution (local vs remote)
- Batch operations optimization
- Retry logic for network failures
*/