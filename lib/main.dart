import 'package:flutter/material.dart';
import 'screen/login_screen.dart';

void main() {
  runApp(const GameStatsApp());
}

class GameStatsApp extends StatelessWidget {
  const GameStatsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Game Stats Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}
