// FILE: lib/models/match.dart
// PURPOSE: Core Match model - Single source of truth for match data
// RULE: Game-agnostic. Universal format. This is what gets stored.
import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'match.g.dart'; // Generated file for Hive adapter

/// Represents a single gaming match/session
/// This is the ONLY model that gets stored in the database/repository
/// All game-specific details are normalized into this universal format
@HiveType(typeId: 0) // Unique ID for this type in Hive
class Match extends Equatable {
  /// Unique identifier for this match
  @HiveField(0)
  final String id;

  /// Reference to the game this match belongs to
  @HiveField(1)
  final String gameId;

  /// Match outcome - true for win, false for loss
  @HiveField(2)
  final bool isWin;

  /// Game mode (e.g., "Ranked", "Casual", "Deathmatch")
  @HiveField(3)
  final String mode;

  /// When this match was played
  @HiveField(4)
  final DateTime date;

  /// Final score (format varies by game, stored as string)
  /// Examples: "13-8", "25-15-10" (kills-deaths-assists)
  @HiveField(5)
  final String score;

  /// Where this match came from
  /// 'manual' - User added manually
  /// 'api' - Fetched from game API
  @HiveField(6)
  final String source;

  const Match({
    required this.id,
    required this.gameId,
    required this.isWin,
    required this.mode,
    required this.date,
    required this.score,
    required this.source,
  });


  // SERIALIZATION (for storage/network)

  /// Convert Match to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'gameId': gameId,
      'isWin': isWin,
      'mode': mode,
      'date': date.toIso8601String(),
      'score': score,
      'source': source,
    };
  }

  /// Create Match from JSON (from storage/API)
  factory Match.fromJson(Map<String, dynamic> json) {
    return Match(
      id: json['id'] as String,
      gameId: json['gameId'] as String,
      isWin: json['isWin'] as bool,
      mode: json['mode'] as String,
      date: DateTime.parse(json['date'] as String),
      score: json['score'] as String,
      source: json['source'] as String,
    );
  }
  // COPY WITH (for immutability)
  /// Create a copy with modified fields
  /// Used when updating matches
  Match copyWith({
    String? id,
    String? gameId,
    bool? isWin,
    String? mode,
    DateTime? date,
    String? score,
    String? source,
  }) {
    return Match(
      id: id ?? this.id,
      gameId: gameId ?? this.gameId,
      isWin: isWin ?? this.isWin,
      mode: mode ?? this.mode,
      date: date ?? this.date,
      score: score ?? this.score,
      source: source ?? this.source,
    );
  }

  // EQUALITY (for testing & state comparison)
  @override
  List<Object?> get props => [id, gameId, isWin, mode, date, score, source];

  @override
  bool get stringify => true;

  // FACTORY CONSTRUCTORS (convenience)

  /// Create a manual match (user-added)
  factory Match.manual({
    required String id,
    required String gameId,
    required bool isWin,
    required String mode,
    required DateTime date,
    required String score,
  }) {
    return Match(
      id: id,
      gameId: gameId,
      isWin: isWin,
      mode: mode,
      date: date,
      score: score,
      source: 'manual',
    );
  }

  /// Create an API-sourced match
  factory Match.fromApi({
    required String id,
    required String gameId,
    required bool isWin,
    required String mode,
    required DateTime date,
    required String score,
  }) {
    return Match(
      id: id,
      gameId: gameId,
      isWin: isWin,
      mode: mode,
      date: date,
      score: score,
      source: 'api',
    );
  }
}

// CONSTANTS
/// Match source types
class MatchSource {
  static const String manual = 'manual';
  static const String api = 'api';
}