import 'package:flutter/material.dart';
import 'package:game_stats/data/fake_data.dart';
import 'package:game_stats/models/game.dart';

//Add Match Screen
class AddMatchScreen extends StatefulWidget {
  const AddMatchScreen({super.key});

  @override
  State<AddMatchScreen> createState() => _AddMatchScreenState();
}

class _AddMatchScreenState extends State<AddMatchScreen> {
  final _gameModeController = TextEditingController();
  final _scoreController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedGame;
  String? _selectedResult;

  @override
  void dispose() {
    _gameModeController.dispose();
    _scoreController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final games = getFakeGames();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Match'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            value: _selectedGame,
            decoration: InputDecoration(
              labelText: 'Game',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: games.map((game) {
              return DropdownMenuItem(value: game.name, child: Text(game.name));
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedGame = value;
              });
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedResult,
            decoration: InputDecoration(
              labelText: 'Result',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: const [
              DropdownMenuItem(value: 'win', child: Text('Win')),
              DropdownMenuItem(value: 'loss', child: Text('Loss')),
            ],
            onChanged: (value) {
              setState(() {
                _selectedResult = value;
              });
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _gameModeController,
            decoration: InputDecoration(
              labelText: 'Game Mode',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _scoreController,
            decoration: InputDecoration(
              labelText: 'Score',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notesController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Notes (optional)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              // TODO: Save match data
              Navigator.of(context).pop();
            },
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
            child: const Text('Save Match'),
          ),
        ],
      ),
    );
  }
}
