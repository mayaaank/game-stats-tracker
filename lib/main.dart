import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'bloc/match/match_bloc.dart';
import 'bloc/match/match_event.dart';
import 'bloc/game/game_bloc.dart';
import 'bloc/game/game_event.dart';

import 'data/datasources/local/match_local_datasource_hive.dart';
import 'data/datasources/local/game_local_datasource.dart';
import 'data/repositories/match_repository.dart';
import 'data/repositories/game_repository.dart';

import 'models/match.dart';
import 'models/game.dart';
import 'screens/login/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  // Register adapters
  Hive.registerAdapter(MatchAdapter());
  Hive.registerAdapter(GameAdapter());

  // Open boxes
  final matchBox = await Hive.openBox<Match>('matches');
  final gameBox = await Hive.openBox<Game>('games');

  // Create data sources
  final matchDataSource = MatchLocalDataSourceHive(matchBox);
  final gameDataSource = GameLocalDataSourceHive(gameBox);

  // Create repositories
  final matchRepository = MatchRepository(localDataSource: matchDataSource);
  final gameRepository = GameRepository(localDataSource: gameDataSource);

  runApp(GameStatsApp(
    matchRepository: matchRepository,
    gameRepository: gameRepository,
  ));
}

class GameStatsApp extends StatelessWidget {
  final MatchRepository matchRepository;
  final GameRepository gameRepository;

  const GameStatsApp({
    super.key,
    required this.matchRepository,
    required this.gameRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => MatchBloc(
            repository: matchRepository,
          )..add(const LoadMatches()),
        ),
        BlocProvider(
          create: (_) => GameBloc(
            repository: gameRepository,
          )..add(const LoadGames()),
        ),
      ],
      child: MaterialApp(
        title: 'Game Stats Tracker',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        home: const LoginScreen(),
      ),
    );
  }
}