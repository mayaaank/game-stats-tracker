// lib/data/datasources/local/game_local_datasource.dart

import 'package:hive/hive.dart';
import '../../../models/game.dart';

abstract class GameLocalDataSource {
  Future<List<Game>> getGames();
  Future<Game?> getGameById(String id);
  Future<void> addGame(Game game);
  Future<void> updateGame(Game game);
  Future<void> deleteGame(String id);
  Future<void> clearAll();
  Future<int> getGameCount();
}

class GameLocalDataSourceHive implements GameLocalDataSource {
  final Box<Game> _box;

  GameLocalDataSourceHive(this._box);

  @override
  Future<List<Game>> getGames() async {
    return _box.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  @override
  Future<Game?> getGameById(String id) async {
    return _box.get(id);
  }

  @override
  Future<void> addGame(Game game) async {
    if (_box.containsKey(game.id)) {
      throw DuplicateGameException('Game already exists');
    }
    await _box.put(game.id, game);
  }

  @override
  Future<void> updateGame(Game game) async {
    if (!_box.containsKey(game.id)) {
      throw GameNotFoundException('Game not found');
    }
    await _box.put(game.id, game);
  }

  @override
  Future<void> deleteGame(String id) async {
    if (!_box.containsKey(id)) {
      throw GameNotFoundException('Game not found');
    }
    await _box.delete(id);
  }

  @override
  Future<void> clearAll() async {
    await _box.clear();
  }

  @override
  Future<int> getGameCount() async {
    return _box.length;
  }
}

class DuplicateGameException implements Exception {
  final String message;
  DuplicateGameException(this.message);
}

class GameNotFoundException implements Exception {
  final String message;
  GameNotFoundException(this.message);
}