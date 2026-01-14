import 'package:flutter/material.dart';
import 'package:game_stats/models/game.dart';
import 'package:game_stats/models/match.dart';

List<Game> getFakeGames() {
  return [
    Game(
      name: 'Valorant',
      totalMatches: 45,
      wins: 28,
      losses: 17,
      winRate: 62.2,
      icon: Icons.sports_esports,
      color: Colors.red,
    ),
    Game(
      name: 'CS:GO',
      totalMatches: 32,
      wins: 18,
      losses: 14,
      winRate: 56.3,
      icon: Icons.sports_esports,
      color: Colors.orange,
    ),
    Game(
      name: 'League of Legends',
      totalMatches: 67,
      wins: 35,
      losses: 32,
      winRate: 52.2,
      icon: Icons.sports_esports,
      color: Colors.blue,
    ),
  ];
}

List<Match> getFakeMatches() {
  return [
    Match(isWin: true, mode: 'Ranked', date: 'Jan 14, 2026', score: '13-8'),
    Match(isWin: false, mode: 'Ranked', date: 'Jan 13, 2026', score: '10-13'),
    Match(isWin: true, mode: 'Casual', date: 'Jan 12, 2026', score: '13-5'),
    Match(isWin: true, mode: 'Ranked', date: 'Jan 11, 2026', score: '13-11'),
    Match(isWin: false, mode: 'Ranked', date: 'Jan 10, 2026', score: '9-13'),
  ];
}
