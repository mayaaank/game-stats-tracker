import 'package:flutter/material.dart';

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
}
