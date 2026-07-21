// lib/screens/home/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/match/match_bloc.dart';
import '../../bloc/match/match_state.dart';
import '../../bloc/match/match_event.dart';
import '../../bloc/game/game_bloc.dart';
import '../../bloc/game/game_state.dart';
import '../../bloc/game/game_event.dart';
import '../../models/game.dart';
import '../game_stats/game_stats_screen.dart';
import '../profile/profile_screen.dart';
import '../add_game/add_game_screen.dart';
import '../add_match/add_match_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Games'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<MatchBloc>().add(const RefreshMatches());
              context.read<GameBloc>().add(const RefreshGames());
            },
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
            tooltip: 'Profile',
          ),
        ],
      ),
      body: BlocBuilder<GameBloc, GameState>(
        builder: (context, gameState) {
          if (gameState is GameLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (gameState is GameError) {
            return _buildErrorState(context, gameState.message);
          }

          if (gameState is GameLoaded) {
            if (!gameState.hasGames) {
              return _buildEmptyState(context);
            }

            return BlocBuilder<MatchBloc, MatchState>(
              builder: (context, matchState) {
                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<MatchBloc>().add(const RefreshMatches());
                    context.read<GameBloc>().add(const RefreshGames());
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: gameState.games.length,
                    itemBuilder: (context, index) {
                      final game = gameState.games[index];

                      int totalMatches = 0;
                      double winRate = 0.0;

                      if (matchState is MatchLoaded) {
                        final stats = matchState.getStatsForGame(game.id);
                        totalMatches = stats?.totalMatches ?? 0;
                        winRate = stats?.winRate ?? 0.0;
                      }

                      return _buildGameCard(
                        context: context,
                        game: game,
                        totalMatches: totalMatches,
                        winRate: winRate,
                      );
                    },
                  ),
                );
              },
            );
          }

          return const Center(child: CircularProgressIndicator());
        },
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'addMatch',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const AddMatchScreen()),
              );
            },
            tooltip: 'Add Match',
            child: const Icon(Icons.add),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.small(
            heroTag: 'addGame',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const AddGameScreen()),
              );
            },
            tooltip: 'Add Game',
            child: const Icon(Icons.videogame_asset),
          ),
        ],
      ),
    );
  }

  Widget _buildGameCard({
    required BuildContext context,
    required Game game,
    required int totalMatches,
    required double winRate,
  }) {
    final hasMatches = totalMatches > 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: hasMatches ? 2 : 1,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => GameStatsScreen(game: game),
            ),
          );
        },
        onLongPress: () => _showGameOptions(context, game),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: game.color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(game.icon, color: Colors.white, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$totalMatches ${totalMatches == 1 ? 'match' : 'matches'}',
                      style: TextStyle(
                        color: hasMatches ? Colors.grey : Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${winRate.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: hasMatches ? _getWinRateColor(winRate) : Colors.grey[600],
                    ),
                  ),
                  Text(
                    'Win Rate',
                    style: TextStyle(
                      fontSize: 12,
                      color: hasMatches ? Colors.grey : Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showGameOptions(BuildContext context, Game game) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete Game'),
              onTap: () {
                Navigator.pop(context);
                _confirmDelete(context, game);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Game game) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Game'),
        content: Text('Delete ${game.name}? All matches will remain.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              context.read<GameBloc>().add(DeleteGame(game.id));
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sports_esports_outlined, size: 64, color: Colors.grey[600]),
            const SizedBox(height: 16),
            const Text('No Games Yet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Add your first game to start tracking', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const AddGameScreen()),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Game'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            const Text('Error Loading Games', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(message, style: TextStyle(color: Colors.grey[600]), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => context.read<GameBloc>().add(const RefreshGames()),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Color _getWinRateColor(double winRate) {
    if (winRate >= 60) return Colors.green;
    if (winRate >= 50) return Colors.lightGreen;
    if (winRate >= 40) return Colors.orange;
    return Colors.red;
  }
}