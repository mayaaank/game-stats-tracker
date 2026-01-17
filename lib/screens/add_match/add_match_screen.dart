// FILE: lib/screens/add_match/add_match_screen.dart
// PURPOSE: Form to add new match - dispatches AddMatch event
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

// BLoC
import '../../bloc/match/match_bloc.dart';
import '../../bloc/match/match_event.dart';
import '../../bloc/match/match_state.dart';

// Models
import '../../models/match.dart';

// Temporary data source
import '../../data/datasources/local/fake_data.dart';

class AddMatchScreen extends StatefulWidget {
  const AddMatchScreen({super.key});

  @override
  State<AddMatchScreen> createState() => _AddMatchScreenState();
}

class _AddMatchScreenState extends State<AddMatchScreen> {
  final _formKey = GlobalKey<FormState>();
  final _gameModeController = TextEditingController();
  final _scoreController = TextEditingController();
  final _notesController = TextEditingController();
  final _uuid = const Uuid();

  String? _selectedGame;
  String? _selectedGameId;
  String? _selectedResult;
  bool _isSaving = false;

  @override
  void dispose() {
    _gameModeController.dispose();
    _scoreController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveMatch() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedGameId == null) {
      _showError('Please select a game');
      return;
    }

    if (_selectedResult == null) {
      _showError('Please select a result');
      return;
    }

    setState(() => _isSaving = true);

    final match = Match.manual(
      id: _uuid.v4(),
      gameId: _selectedGameId!,
      isWin: _selectedResult == 'win',
      mode: _gameModeController.text.trim(),
      date: DateTime.now(),
      score: _scoreController.text.trim(),
    );

    context.read<MatchBloc>().add(AddMatch(match));
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Match added successfully!'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final games = getFakeGames();

    return BlocListener<MatchBloc, MatchState>(
      listener: (context, state) async {
        if (state is MatchAdded) {
          _showSuccess();
          await Future.delayed(const Duration(milliseconds: 300));
          // FIX: Store context and mounted check before async gap
          if (!context.mounted) return;
          Navigator.pop(context);
        }

        if (state is MatchError) {
          setState(() => _isSaving = false);
          _showError(state.message);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Add Match')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Game Selection
              DropdownButtonFormField<String>(
                // FIX: Changed from 'value' to 'initialValue'
                initialValue: _selectedGame,
                decoration: _inputDecoration('Game'),
                items: games.map((game) {
                  return DropdownMenuItem(
                    value: game.name,
                    onTap: () {
                      _selectedGameId =
                          game.name.toLowerCase().replaceAll(' ', '_');
                    },
                    child: Text(game.name),
                  );
                }).toList(),
                onChanged: _isSaving
                    ? null
                    : (value) => setState(() => _selectedGame = value),
                validator: (value) =>
                value == null ? 'Please select a game' : null,
              ),
              const SizedBox(height: 16),

              // Result
              DropdownButtonFormField<String>(
                // FIX: Changed from 'value' to 'initialValue'
                initialValue: _selectedResult,
                decoration: _inputDecoration('Result'),
                items: const [
                  DropdownMenuItem(value: 'win', child: Text('Win')),
                  DropdownMenuItem(value: 'loss', child: Text('Loss')),
                ],
                onChanged: _isSaving
                    ? null
                    : (value) => setState(() => _selectedResult = value),
                validator: (value) =>
                value == null ? 'Please select a result' : null,
              ),
              const SizedBox(height: 16),

              // Mode
              TextFormField(
                controller: _gameModeController,
                enabled: !_isSaving,
                decoration: _inputDecoration('Game Mode',
                    hint: 'Ranked, Casual'),
                validator: (value) =>
                value == null || value.trim().isEmpty
                    ? 'Please enter game mode'
                    : null,
              ),
              const SizedBox(height: 16),

              // Score
              TextFormField(
                controller: _scoreController,
                enabled: !_isSaving,
                decoration:
                _inputDecoration('Score', hint: '13-8 or 25-15-10'),
                validator: (value) =>
                value == null || value.trim().isEmpty
                    ? 'Please enter score'
                    : null,
              ),
              const SizedBox(height: 16),

              // Notes
              TextField(
                controller: _notesController,
                enabled: !_isSaving,
                maxLines: 3,
                decoration: _inputDecoration('Notes (optional)'),
              ),
              const SizedBox(height: 24),

              // Save Button
              FilledButton(
                onPressed: _isSaving ? null : _saveMatch,
                child: _isSaving
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Text('Save Match'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}