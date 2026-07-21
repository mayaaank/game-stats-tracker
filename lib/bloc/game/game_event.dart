// lib/bloc/game/game_event.dart

import 'package:equatable/equatable.dart';
import '../../models/game.dart';

sealed class GameEvent extends Equatable {
  const GameEvent();

  @override
  List<Object?> get props => [];
}

class LoadGames extends GameEvent {
  const LoadGames();
}

class AddGame extends GameEvent {
  final Game game;

  const AddGame(this.game);

  @override
  List<Object?> get props => [game];
}

class UpdateGame extends GameEvent {
  final Game game;

  const UpdateGame(this.game);

  @override
  List<Object?> get props => [game];
}

class DeleteGame extends GameEvent {
  final String gameId;

  const DeleteGame(this.gameId);

  @override
  List<Object?> get props => [gameId];
}

class RefreshGames extends GameEvent {
  const RefreshGames();
}