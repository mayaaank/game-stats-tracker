package data.datasources.local;// ============================================================================
// FILE: lib/data/datasources/local/match_local_datasource.dart
// PURPOSE: In-memory storage for matches (Phase 1)
// RULE: Single source of truth. Repository talks only to this.
// ============================================================================

import '../../../models/match.dart';

/// Local datasource for match storage
/// Phase 1: In-memory (data lost on restart)
/// Phase 2: Will be replaced with Hive/SQLite (same interface)
abstract class MatchLocalDataSource {
  /// Get all matches
  Future<List<Match>> getMatches();

  /// Get matches for specific game
  Future<List<Match>> getMatchesByGame(String gameId);

  /// Get single match by ID
  Future<Match?> getMatchById(String id);

  /// Add new match
  Future<void> addMatch(Match match);

  /// Update existing match
  Future<void> updateMatch(Match match);

  /// Delete match
  Future<void> deleteMatch(String id);

  /// Delete all matches for a game
  Future<void> deleteMatchesByGame(String gameId);

  /// Clear all matches
  Future<void> clearAll();

  /// Get match count
  Future<int> getMatchCount();
}

// ============================================================================
// IMPLEMENTATION: IN-MEMORY STORAGE
// ============================================================================

class MatchLocalDataSourceImpl implements MatchLocalDataSource {
  // In-memory storage (List simulates database)
  final List<Match> _matches = [];

  // Simulated network delay (makes it feel real)
  static const _delay = Duration(milliseconds: 100);

  // ============================================================================
  // GET OPERATIONS
  // ============================================================================

  @override
  Future<List<Match>> getMatches() async {
    await Future.delayed(_delay);
    // Return copy to prevent external modification
    return List<Match>.from(_matches);
  }

  @override
  Future<List<Match>> getMatchesByGame(String gameId) async {
    await Future.delayed(_delay);
    return _matches.where((match) => match.gameId == gameId).toList();
  }

  @override
  Future<Match?> getMatchById(String id) async {
    await Future.delayed(_delay);
    try {
      return _matches.firstWhere((match) => match.id == id);
    } catch (e) {
      return null; // Match not found
    }
  }

  @override
  Future<int> getMatchCount() async {
    await Future.delayed(_delay);
    return _matches.length;
  }

  // ============================================================================
  // CREATE OPERATION
  // ============================================================================

  @override
  Future<void> addMatch(Match match) async {
    await Future.delayed(_delay);

    // Validate: ID must be unique
    final exists = _matches.any((m) => m.id == match.id);
    if (exists) {
      throw DuplicateMatchException('Match with ID ${match.id} already exists');
    }

    _matches.add(match);
  }

  // ============================================================================
  // UPDATE OPERATION
  // ============================================================================

  @override
  Future<void> updateMatch(Match match) async {
    await Future.delayed(_delay);

    final index = _matches.indexWhere((m) => m.id == match.id);

    if (index == -1) {
      throw MatchNotFoundException('Match with ID ${match.id} not found');
    }

    _matches[index] = match;
  }

  // ============================================================================
  // DELETE OPERATIONS
  // ============================================================================

  @override
  Future<void> deleteMatch(String id) async {
    await Future.delayed(_delay);

    final removed = _matches.removeWhere((match) => match.id == id);

    if (removed == 0) {
      throw MatchNotFoundException('Match with ID $id not found');
    }
  }

  @override
  Future<void> deleteMatchesByGame(String gameId) async {
    await Future.delayed(_delay);
    _matches.removeWhere((match) => match.gameId == gameId);
  }

  @override
  Future<void> clearAll() async {
    await Future.delayed(_delay);
    _matches.clear();
  }

  // ============================================================================
  // HELPER METHODS (for testing/debugging)
  // ============================================================================

  /// Get current match count (synchronous, for debugging)
  int get currentCount => _matches.length;

  /// Check if datasource is empty
  bool get isEmpty => _matches.isEmpty;

  /// Get all matches synchronously (for testing only)
  List<Match> getAllSync() => List<Match>.from(_matches);
}

// ============================================================================
// CUSTOM EXCEPTIONS
// ============================================================================

/// Thrown when trying to add a match with duplicate ID
class DuplicateMatchException implements Exception {
  final String message;
  DuplicateMatchException(this.message);

  @override
  String toString() => 'DuplicateMatchException: $message';
}

/// Thrown when trying to access/update/delete non-existent match
class MatchNotFoundException implements Exception {
  final String message;
  MatchNotFoundException(this.message);

  @override
  String toString() => 'MatchNotFoundException: $message';
}

// ============================================================================
// WHY THIS STRUCTURE?
// ============================================================================
/*
1. INTERFACE SEPARATION:
   - Abstract class defines contract
   - Implementation can be swapped
   - Repository doesn't care about storage mechanism

2. FUTURE-PROOF:
   - Same interface for Hive/SQLite later
   - Just create new implementation
   - No changes to repository or bloc

3. ERROR HANDLING:
   - Custom exceptions for clarity
   - Repository can catch and handle appropriately
   - Clear error messages

4. TESTING:
   - Easy to mock
   - Synchronous getters for test assertions
   - Can verify state directly

5. SIMULATED ASYNC:
   - Delay makes it feel like real database
   - Helps catch timing issues early
   - Better represents production behavior

6. DATA INTEGRITY:
   - Returns copies (prevents external mutation)
   - ID uniqueness validation
   - Clear error messages

MIGRATION PATH (Phase 2):
----------------------
class MatchLocalDataSourceHive implements MatchLocalDataSource {
  final Box<Match> _box;
  
  @override
  Future<List<Match>> getMatches() async {
    return _box.values.toList();
  }
  
  // ... same interface, different storage
}
*/