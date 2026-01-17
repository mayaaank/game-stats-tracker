import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'bloc/match/match_bloc.dart';
import 'bloc/match/match_event.dart';

import 'data/datasources/local/match_local_datasource_hive.dart';
import 'data/repositories/match_repository.dart';

import 'models/match.dart';
import 'screens/login/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(MatchAdapter());

  final matchBox = await Hive.openBox<Match>('matches');

  final dataSource = MatchLocalDataSourceHive(matchBox);
  final repository = MatchRepository(localDataSource: dataSource);

  runApp(GameStatsApp(repository: repository));
}

class GameStatsApp extends StatelessWidget {
  final MatchRepository repository;

  const GameStatsApp({
    super.key,
    required this.repository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => MatchBloc(
            repository: repository,
          )..add(const LoadMatches()),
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
