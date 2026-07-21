// lib/bloc/game/game_state.dart

import 'package:equatable/equatable.dart';
import '../../models/game.dart';

sealed class GameState extends Equatable {
  const GameState();

  @override
  List<Object?> get props => [];
}

class GameInitial extends GameState {
  const GameInitial();
}

class GameLoading extends GameState {
  const GameLoading();
}

class GameLoaded extends GameState {
  final List<Game> games;

  const GameLoaded(this.games);

  Game? getGameById(String id) {
    try {
      return games.firstWhere((g) => g.id == id);
    } catch (_) {
      return null;
    }
  }

  bool get hasGames => games.isNotEmpty;
  int get gameCount => games.length;

  @override
  List<Object?> get props => [games];
}

class GameAdded extends GameState {
  final Game addedGame;
  final List<Game> allGames;

  const GameAdded({required this.addedGame, required this.allGames});

  @override
  List<Object?> get props => [addedGame, allGames];
}

class GameUpdated extends GameState {
  final Game updatedGame;
  final List<Game> allGames;

  const GameUpdated({required this.updatedGame, required this.allGames});

  @override
  List<Object?> get props => [updatedGame, allGames];
}

class GameDeleted extends GameState {
  final String deletedGameId;
  final List<Game> allGames;

  const GameDeleted({required this.deletedGameId, required this.allGames});

  @override
  List<Object?> get props => [deletedGameId, allGames];
}

class GameError extends GameState {
  final String message;

  const GameError(this.message);

  @override
  List<Object?> get props => [message];
}