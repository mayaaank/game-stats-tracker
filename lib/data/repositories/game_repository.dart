// lib/data/repositories/game_repository.dart

import '../../models/game.dart';
import '../datasources/local/game_local_datasource.dart';

class GameRepository {
  final GameLocalDataSource _localDataSource;

  GameRepository({required GameLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  Future<List<Game>> getGames() async {
    try {
      return await _localDataSource.getGames();
    } catch (e) {
      throw GameRepositoryException('Failed to fetch games: $e');
    }
  }

  Future<Game?> getGameById(String id) async {
    try {
      if (id.isEmpty) {
        throw GameRepositoryException('Game ID cannot be empty');
      }
      return await _localDataSource.getGameById(id);
    } catch (e) {
      throw GameRepositoryException('Failed to fetch game: $e');
    }
  }

  Future<Game> addGame(Game game) async {
    try {
      _validateGame(game);
      await _localDataSource.addGame(game);
      return game;
    } on DuplicateGameException {
      rethrow;
    } catch (e) {
      throw GameRepositoryException('Failed to add game: $e');
    }
  }

  Future<Game> updateGame(Game game) async {
    try {
      _validateGame(game);
      await _localDataSource.updateGame(game);
      return game;
    } on GameNotFoundException {
      rethrow;
    } catch (e) {
      throw GameRepositoryException('Failed to update game: $e');
    }
  }

  Future<void> deleteGame(String id) async {
    try {
      if (id.isEmpty) {
        throw GameRepositoryException('Game ID cannot be empty');
      }
      await _localDataSource.deleteGame(id);
    } on GameNotFoundException {
      rethrow;
    } catch (e) {
      throw GameRepositoryException('Failed to delete game: $e');
    }
  }

  Future<void> clearAllGames() async {
    try {
      await _localDataSource.clearAll();
    } catch (e) {
      throw GameRepositoryException('Failed to clear games: $e');
    }
  }

  Future<int> getGameCount() async {
    try {
      return await _localDataSource.getGameCount();
    } catch (e) {
      throw GameRepositoryException('Failed to get game count: $e');
    }
  }

  void _validateGame(Game game) {
    if (game.id.isEmpty) {
      throw GameRepositoryException('Game ID cannot be empty');
    }
    if (game.name.trim().isEmpty) {
      throw GameRepositoryException('Game name cannot be empty');
    }
  }
}

class GameRepositoryException implements Exception {
  final String message;
  GameRepositoryException(this.message);
}