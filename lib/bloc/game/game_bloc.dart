// lib/bloc/game/game_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/game_repository.dart';
import 'game_event.dart';
import 'game_state.dart';
// At the top of lib/bloc/game/game_bloc.dart
import '../../core/exceptions/game_exceptions.dart';
class GameBloc extends Bloc<GameEvent, GameState> {
  final GameRepository _repository;

  GameBloc({required GameRepository repository})
      : _repository = repository,
        super(const GameInitial()) {
    on<LoadGames>(_onLoadGames);
    on<AddGame>(_onAddGame);
    on<UpdateGame>(_onUpdateGame);
    on<DeleteGame>(_onDeleteGame);
    on<RefreshGames>(_onRefreshGames);
  }

  Future<void> _onLoadGames(
      LoadGames event,
      Emitter<GameState> emit,
      ) async {
    try {
      emit(const GameLoading());
      final games = await _repository.getGames();
      emit(GameLoaded(games));
    } catch (e) {
      emit(GameError('Failed to load games: $e'));
    }
  }

  Future<void> _onAddGame(
      AddGame event,
      Emitter<GameState> emit,
      ) async {
    try {
      emit(const GameLoading());
      await _repository.addGame(event.game);
      final allGames = await _repository.getGames();
      emit(GameAdded(addedGame: event.game, allGames: allGames));
      emit(GameLoaded(allGames));
    } on DuplicateGameException catch (e) {
      emit(GameError(e.message));
    } catch (e) {
      emit(GameError('Failed to add game: $e'));
    }
  }

  Future<void> _onUpdateGame(
      UpdateGame event,
      Emitter<GameState> emit,
      ) async {
    try {
      emit(const GameLoading());
      await _repository.updateGame(event.game);
      final allGames = await _repository.getGames();
      emit(GameUpdated(updatedGame: event.game, allGames: allGames));
      emit(GameLoaded(allGames));
    } on GameNotFoundException catch (e) {
      emit(GameError(e.message));
    } catch (e) {
      emit(GameError('Failed to update game: $e'));
    }
  }

  Future<void> _onDeleteGame(
      DeleteGame event,
      Emitter<GameState> emit,
      ) async {
    try {
      emit(const GameLoading());
      await _repository.deleteGame(event.gameId);
      final allGames = await _repository.getGames();
      emit(GameDeleted(deletedGameId: event.gameId, allGames: allGames));
      emit(GameLoaded(allGames));
    } on GameNotFoundException catch (e) {
      emit(GameError(e.message));
    } catch (e) {
      emit(GameError('Failed to delete game: $e'));
    }
  }

  Future<void> _onRefreshGames(
      RefreshGames event,
      Emitter<GameState> emit,
      ) async {
    await _onLoadGames(const LoadGames(), emit);
  }
}