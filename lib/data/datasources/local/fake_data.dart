// ============================================================================
// FILE: lib/data/datasources/local/fake_data.dart
// PURPOSE: Temporary fake data for games (will be replaced by GameBloc)
// NOTE: This file will be deleted when proper state management is added
// ============================================================================

import 'package:flutter/material.dart';
import '../../../models/game.dart';

/// Get fake games for UI development
/// TODO: Replace with GameBloc
List<Game> getFakeGames() {
  return [
    Game(
      name: 'Valorant',
      totalMatches: 0, // Will be calculated from actual matches
      wins: 0,
      losses: 0,
      winRate: 0.0,
      icon: Icons.sports_esports,
      color: Colors.red,
    ),
    Game(
      name: 'CS:GO',
      totalMatches: 0, // Will be calculated from actual matches
      wins: 0,
      losses: 0,
      winRate: 0.0,
      icon: Icons.sports_esports,
      color: Colors.orange,
    ),
    Game(
      name: 'League of Legends',
      totalMatches: 0, // Will be calculated from actual matches
      wins: 0,
      losses: 0,
      winRate: 0.0,
      icon: Icons.sports_esports,
      color: Colors.blue,
    ),
  ];
}

// ============================================================================
// OLD getFakeMatches() REMOVED
// Matches are now managed by MatchBloc and stored in MatchLocalDataSource
// ============================================================================