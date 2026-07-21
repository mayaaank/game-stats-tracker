import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:game_stats/main.dart';
import 'package:game_stats/models/match.dart';
import 'package:game_stats/models/game.dart';
import 'package:game_stats/data/datasources/local/match_local_datasource_hive.dart';
import 'package:game_stats/data/datasources/local/game_local_datasource.dart';
import 'package:game_stats/data/repositories/match_repository.dart';
import 'package:game_stats/data/repositories/game_repository.dart';

void main() {
  late Box<Match> matchBox;
  late Box<Game> gameBox;
  late MatchRepository matchRepository;
  late GameRepository gameRepository;

  setUpAll(() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(MatchAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(GameAdapter());
    }
  });

  setUp(() async {
    matchBox = await Hive.openBox<Match>('test_matches');
    gameBox = await Hive.openBox<Game>('test_games');

    final matchDataSource = MatchLocalDataSourceHive(matchBox);
    final gameDataSource = GameLocalDataSourceHive(gameBox);

    matchRepository = MatchRepository(localDataSource: matchDataSource);
    gameRepository = GameRepository(localDataSource: gameDataSource);
  });

  tearDown(() async {
    await matchBox.clear();
    await matchBox.close();
    await gameBox.clear();
    await gameBox.close();
  });

  tearDownAll(() async {
    await Hive.deleteBoxFromDisk('test_matches');
    await Hive.deleteBoxFromDisk('test_games');
  });

  testWidgets('App builds without crashing', (tester) async {
    await tester.pumpWidget(
      GameStatsApp(
        matchRepository: matchRepository,
        gameRepository: gameRepository,
      ),
    );

    expect(find.byType(GameStatsApp), findsOneWidget);
  });

  testWidgets('App shows login screen initially', (tester) async {
    await tester.pumpWidget(
      GameStatsApp(
        matchRepository: matchRepository,
        gameRepository: gameRepository,
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('GAME STATS'), findsOneWidget);
  });
}