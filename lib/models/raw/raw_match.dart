// ============================================================================
// FILE: lib/models/raw/raw_match.dart
// PURPOSE: Raw API response model - Game-specific, temporary, unstable
// RULE: Never stored. Only exists during API → Match transformation
// ============================================================================

/// Base class for all raw API responses
/// Each game (BGMI, CSGO, Valorant) will have its own RawMatch implementation
/// This exists to handle the fact that different game APIs return different formats
abstract class RawMatch {
  /// Convert this raw API response to universal Match model
  /// This method will be implemented by adapters
  /// We don't implement it here - adapters do the transformation
  const RawMatch();
}

// ============================================================================
// BGMI RAW MATCH (Example structure)
// ============================================================================

/// Raw match data from BGMI API
/// Structure matches BGMI's actual API response
class BgmiRawMatch extends RawMatch {
  final String matchId;
  final String playerId;
  final String gameMode;
  final int rank; // Final placement (1-100)
  final int kills;
  final int deaths;
  final int assists;
  final int damage;
  final int survivalTime;
  final String matchDate;
  final Map<String, dynamic> additionalStats;

  const BgmiRawMatch({
    required this.matchId,
    required this.playerId,
    required this.gameMode,
    required this.rank,
    required this.kills,
    required this.deaths,
    required this.assists,
    required this.damage,
    required this.survivalTime,
    required this.matchDate,
    this.additionalStats = const {},
  });

  factory BgmiRawMatch.fromJson(Map<String, dynamic> json) {
    return BgmiRawMatch(
      matchId: json['match_id'] as String,
      playerId: json['player_id'] as String,
      gameMode: json['game_mode'] as String,
      rank: json['rank'] as int,
      kills: json['kills'] as int,
      deaths: json['deaths'] as int,
      assists: json['assists'] as int,
      damage: json['damage'] as int,
      survivalTime: json['survival_time'] as int,
      matchDate: json['match_date'] as String,
      additionalStats: json['additional_stats'] as Map<String, dynamic>? ?? {},
    );
  }
}

// ============================================================================
// CSGO RAW MATCH (Example structure)
// ============================================================================

/// Raw match data from CSGO API
/// Structure matches Steam/CSGO API response
class CsgoRawMatch extends RawMatch {
  final String matchId;
  final String steamId;
  final String mapName;
  final String gameMode;
  final bool matchWon;
  final int roundsWon;
  final int roundsLost;
  final int kills;
  final int deaths;
  final int assists;
  final int mvps;
  final int score;
  final String matchEndDate;
  final Map<String, dynamic> weaponStats;

  const CsgoRawMatch({
    required this.matchId,
    required this.steamId,
    required this.mapName,
    required this.gameMode,
    required this.matchWon,
    required this.roundsWon,
    required this.roundsLost,
    required this.kills,
    required this.deaths,
    required this.assists,
    required this.mvps,
    required this.score,
    required this.matchEndDate,
    this.weaponStats = const {},
  });

  factory CsgoRawMatch.fromJson(Map<String, dynamic> json) {
    return CsgoRawMatch(
      matchId: json['match_id'] as String,
      steamId: json['steam_id'] as String,
      mapName: json['map_name'] as String,
      gameMode: json['game_mode'] as String,
      matchWon: json['match_won'] as bool,
      roundsWon: json['rounds_won'] as int,
      roundsLost: json['rounds_lost'] as int,
      kills: json['kills'] as int,
      deaths: json['deaths'] as int,
      assists: json['assists'] as int,
      mvps: json['mvps'] as int,
      score: json['score'] as int,
      matchEndDate: json['match_end_date'] as String,
      weaponStats: json['weapon_stats'] as Map<String, dynamic>? ?? {},
    );
  }
}

// ============================================================================
// VALORANT RAW MATCH (Example structure)
// ============================================================================

/// Raw match data from Valorant API
/// Structure matches Riot API response
class ValorantRawMatch extends RawMatch {
  final String matchId;
  final String puuid; // Riot's player unique ID
  final String queueId;
  final String mapId;
  final String agentName;
  final bool matchWon;
  final int roundsWon;
  final int roundsLost;
  final int kills;
  final int deaths;
  final int assists;
  final int combatScore;
  final String matchStartTime;
  final Map<String, dynamic> playerStats;

  const ValorantRawMatch({
    required this.matchId,
    required this.puuid,
    required this.queueId,
    required this.mapId,
    required this.agentName,
    required this.matchWon,
    required this.roundsWon,
    required this.roundsLost,
    required this.kills,
    required this.deaths,
    required this.assists,
    required this.combatScore,
    required this.matchStartTime,
    this.playerStats = const {},
  });

  factory ValorantRawMatch.fromJson(Map<String, dynamic> json) {
    return ValorantRawMatch(
      matchId: json['match_id'] as String,
      puuid: json['puuid'] as String,
      queueId: json['queue_id'] as String,
      mapId: json['map_id'] as String,
      agentName: json['agent_name'] as String,
      matchWon: json['match_won'] as bool,
      roundsWon: json['rounds_won'] as int,
      roundsLost: json['rounds_lost'] as int,
      kills: json['kills'] as int,
      deaths: json['deaths'] as int,
      assists: json['assists'] as int,
      combatScore: json['combat_score'] as int,
      matchStartTime: json['match_start_time'] as String,
      playerStats: json['player_stats'] as Map<String, dynamic>? ?? {},
    );
  }
}

// ============================================================================
// WHY THIS STRUCTURE?
// ============================================================================
/*
1. FLEXIBILITY:
   - Each game has completely different API responses
   - RawMatch allows us to handle any structure
   - When APIs change, only this file updates

2. ISOLATION:
   - Raw data never touches the rest of the app
   - Adapters convert RawMatch → Match
   - App only works with Match

3. TESTING:
   - Easy to mock API responses
   - Can test adapters independently
   - No API dependencies in tests

4. FUTURE-PROOF:
   - Adding new games = add new RawMatch class
   - Existing code unchanged
   - Clear separation of concerns
*/