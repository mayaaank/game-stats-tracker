// ============================================================================
// FILE: lib/screens/home/home_screen.dart
// PURPOSE: Display all games with real-time stats from MatchBloc
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// BLoC
import '../../bloc/match/match_bloc.dart';
import '../../bloc/match/match_state.dart';
import '../../bloc/match/match_event.dart';

// Models
import '../../models/game.dart';

// Screens
import '../add_match/add_match_screen.dart';
import '../game_stats/game_stats_screen.dart';
import '../profile/profile_screen.dart';

// Data (temporary - for game list only)
import '../../data/datasources/local/fake_data.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get game list (temporary - will come from GameBloc in Plan C)
    final games = getFakeGames();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Games'),
        actions: [
          // Refresh button
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<MatchBloc>().add(const RefreshMatches());
            },
            tooltip: 'Refresh stats',
          ),
          // Profile button
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
            },
            tooltip: 'Profile',
          ),
        ],
      ),
      body: BlocBuilder<MatchBloc, MatchState>(
        builder: (context, state) {
          return switch (state) {
          // Initial loading state
            MatchInitial() => const Center(
              child: CircularProgressIndicator(),
            ),

          // Loading state
            MatchLoading() => const Center(
              child: CircularProgressIndicator(),
            ),

          // Data loaded successfully
            MatchLoaded() => _buildLoadedState(context, state, games),

          // Match was just added (show briefly then transition to loaded)
            MatchAdded() => _buildLoadedState(
              context,
              MatchLoaded(
                matches: state.allMatches,
                gameStats: state.gameStats,
                summary: state.summary,
              ),
              games,
            ),

          // Error state
            MatchError() => _buildErrorState(context, state),

          // Fallback
            _ => const Center(child: CircularProgressIndicator()),
          };
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const AddMatchScreen(),
            ),
          );
        },
        tooltip: 'Add Match',
        child: const Icon(Icons.add),
      ),
    );
  }

  // ============================================================================
  // LOADED STATE - Show game list with real stats
  // ============================================================================

  Widget _buildLoadedState(
      BuildContext context,
      MatchLoaded state,
      List<Game> games,
      ) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<MatchBloc>().add(const RefreshMatches());
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: games.length,
        itemBuilder: (context, index) {
          final game = games[index];
          final gameId = game.name.toLowerCase().replaceAll(' ', '_');

          // Get REAL stats from MatchBloc
          final stats = state.getStatsForGame(gameId);

          // Use real stats if available, otherwise show zeros
          final totalMatches = stats?.totalMatches ?? 0;
          final winRate = stats?.winRate ?? 0.0;
          final hasMatches = totalMatches > 0;

          return _buildGameCard(
            context: context,
            game: game,
            totalMatches: totalMatches,
            winRate: winRate,
            hasMatches: hasMatches,
          );
        },
      ),
    );
  }

  // ============================================================================
  // GAME CARD - Individual game display
  // ============================================================================

  Widget _buildGameCard({
    required BuildContext context,
    required Game game,
    required int totalMatches,
    required double winRate,
    required bool hasMatches,
  }) {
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
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Game icon
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: game.color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  game.icon,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),

              // Game info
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
                    Row(
                      children: [
                        Text(
                          '$totalMatches ${totalMatches == 1 ? 'match' : 'matches'}',
                          style: TextStyle(
                            color: hasMatches ? Colors.grey : Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                        if (!hasMatches) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'Start tracking',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.blue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Win rate display
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${winRate.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: hasMatches
                          ? _getWinRateColor(winRate)
                          : Colors.grey[600],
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

  // ============================================================================
  // ERROR STATE
  // ============================================================================

  Widget _buildErrorState(BuildContext context, MatchError state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[300],
            ),
            const SizedBox(height: 16),
            Text(
              'Error Loading Stats',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.message,
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                context.read<MatchBloc>().add(const RefreshMatches());
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  /// Get color based on win rate
  Color _getWinRateColor(double winRate) {
    if (winRate >= 60) return Colors.green;
    if (winRate >= 50) return Colors.lightGreen;
    if (winRate >= 40) return Colors.orange;
    return Colors.red;
  }
}