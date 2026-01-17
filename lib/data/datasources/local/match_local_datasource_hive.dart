// ============================================================================
// FILE: lib/data/datasources/local/match_local_datasource_hive.dart
// PURPOSE: Hive-based persistent storage for matches
// RULE: Same interface as in-memory, different implementation
// ============================================================================

import 'package:hive/hive.dart';
import '../../../models/match.dart';
import 'match_local_datasource.dart';

/// Hive implementation of MatchLocalDataSource
/// Data persists between app restarts
class MatchLocalDataSourceHive implements MatchLocalDataSource {
  final Box<Match> _box;

  MatchLocalDataSourceHive(this._box);

  // ============================================================================
  // GET OPERATIONS
  // ============================================================================

  @override
  Future<List<Match>> getMatches() async {
    // Convert Hive values to List
    return _box.values.toList();
  }

  @override
  Future<List<Match>> getMatchesByGame(String gameId) async {
    return _box.values
        .where((match) => match.gameId == gameId)
        .toList();
  }

  @override
  Future<Match?> getMatchById(String id) async {
    // Hive allows direct key access
    return _box.get(id);
  }

  @override
  Future<int> getMatchCount() async {
    return _box.length;
  }

  // ============================================================================
  // CREATE OPERATION
  // ============================================================================

  @override
  Future<void> addMatch(Match match) async {
    // Check for duplicate
    if (_box.containsKey(match.id)) {
      throw DuplicateMatchException('Match with ID ${match.id} already exists');
    }

    // Store with match ID as key
    await _box.put(match.id, match);
  }

  // ============================================================================
  // UPDATE OPERATION
  // ============================================================================

  @override
  Future<void> updateMatch(Match match) async {
    // Check if exists
    if (!_box.containsKey(match.id)) {
      throw MatchNotFoundException('Match with ID ${match.id} not found');
    }

    // Update (same as put)
    await _box.put(match.id, match);
  }

  // ============================================================================
  // DELETE OPERATIONS
  // ============================================================================

  @override
  Future<void> deleteMatch(String id) async {
    // Check if exists
    if (!_box.containsKey(id)) {
      throw MatchNotFoundException('Match with ID $id not found');
    }

    await _box.delete(id);
  }

  @override
  Future<void> deleteMatchesByGame(String gameId) async {
    // Get all keys for this game
    final keysToDelete = _box.values
        .where((match) => match.gameId == gameId)
        .map((match) => match.id)
        .toList();

    // Delete all at once
    await _box.deleteAll(keysToDelete);
  }

  @override
  Future<void> clearAll() async {
    await _box.clear();
  }

  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  /// Get current count (synchronous)
  int get currentCount => _box.length;

  /// Check if empty
  bool get isEmpty => _box.isEmpty;

  /// Close the box (call on app dispose)
  Future<void> close() async {
    await _box.close();
  }
}

// ============================================================================
// WHY HIVE?
// ============================================================================
/*
1. PERFORMANCE:
   - Fast key-value storage
   - No SQL overhead
   - Optimized for mobile

2. SIMPLICITY:
   - No complex setup
   - Type-safe with adapters
   - Works offline by default

3. FLUTTER-FRIENDLY:
   - Pure Dart implementation
   - No native dependencies
   - Works on all platforms

4. SAME INTERFACE:
   - Implements MatchLocalDataSource
   - No changes to Repository or BLoC
   - Easy to swap back to in-memory for testing

MIGRATION FROM IN-MEMORY:
-------------------------
// Old
final datasource = MatchLocalDataSourceImpl();

// New
final box = await Hive.openBox<Match>('matches');
final datasource = MatchLocalDataSourceHive(box);

That's it! Everything else stays the same.
*/