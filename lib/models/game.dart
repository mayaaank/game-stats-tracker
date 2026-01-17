// ============================================================================
// FILE: lib/models/game.dart
// PURPOSE: Game model - represents a game that user tracks
// NOTE: Stats (totalMatches, wins, losses, winRate) are derived from matches
// ============================================================================

import 'package:flutter/material.dart';

/// Represents a game that the user tracks
/// This is a simple model for now - will be enhanced when GameBloc is added
class Game {
  final String name;
  final int totalMatches;
  final int wins;
  final int losses;
  final double winRate;
  final IconData icon;
  final Color color;

  Game({
    required this.name,
    required this.totalMatches,
    required this.wins,
    required this.losses,
    required this.winRate,
    required this.icon,
    required this.color,
  });

  // Copy with method for updates
  Game copyWith({
    String? name,
    int? totalMatches,
    int? wins,
    int? losses,
    double? winRate,
    IconData? icon,
    Color? color,
  }) {
    return Game(
      name: name ?? this.name,
      totalMatches: totalMatches ?? this.totalMatches,
      wins: wins ?? this.wins,
      losses: losses ?? this.losses,
      winRate: winRate ?? this.winRate,
      icon: icon ?? this.icon,
      color: color ?? this.color,
    );
  }
}