// lib/screens/add_match/add_match_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../bloc/match/match_bloc.dart';
import '../../bloc/match/match_event.dart';
import '../../bloc/match/match_state.dart';
import '../../bloc/game/game_bloc.dart';
import '../../bloc/game/game_state.dart';
import '../../models/match.dart';

class AddMatchScreen extends StatefulWidget {
  const AddMatchScreen({super.key});

  @override
  State<AddMatchScreen> createState() => _AddMatchScreenState();
}

class _AddMatchScreenState extends State<AddMatchScreen> {
  final _formKey = GlobalKey<FormState>();
  final _gameModeController = TextEditingController();
  final _scoreController = TextEditingController();
  final _uuid = const Uuid();

  String? _selectedGameId;
  String? _selectedResult;
  bool _isSaving = false;

  @override
  void dispose() {
    _gameModeController.dispose();
    _scoreController.dispose();
    super.dispose();
  }

  Future<void> _saveMatch() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedGameId == null || _selectedResult == null) return;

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

  @override
  Widget build(BuildContext context) {
    return BlocListener<MatchBloc, MatchState>(
      listener: (context, state) async {
        if (state is MatchAdded) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Match added!'), backgroundColor: Colors.green),
          );
          await Future.delayed(const Duration(milliseconds: 300));
          if (!context.mounted) return;
          Navigator.pop(context);
        }
        if (state is MatchError) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Add Match')),
        body: BlocBuilder<GameBloc, GameState>(
          builder: (context, gameState) {
            if (gameState is GameLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (gameState is GameLoaded) {
              if (!gameState.hasGames) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.sports_esports_outlined, size: 64, color: Colors.grey[600]),
                        const SizedBox(height: 16),
                        const Text('No Games Available', style: TextStyle(fontSize: 20)),
                        const SizedBox(height: 8),
                        Text('Add a game first', style: TextStyle(color: Colors.grey[600])),
                      ],
                    ),
                  ),
                );
              }

              return Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    DropdownButtonFormField<String>(
                      decoration: _inputDecoration('Game'),
                      items: gameState.games.map((game) {
                        return DropdownMenuItem(
                          value: game.id,
                          child: Row(
                            children: [
                              Icon(game.icon, color: game.color, size: 20),
                              const SizedBox(width: 8),
                              Text(game.name),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: _isSaving ? null : (value) => setState(() => _selectedGameId = value),
                      validator: (value) => value == null ? 'Select a game' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: _inputDecoration('Result'),
                      items: const [
                        DropdownMenuItem(value: 'win', child: Text('Win')),
                        DropdownMenuItem(value: 'loss', child: Text('Loss')),
                      ],
                      onChanged: _isSaving ? null : (value) => setState(() => _selectedResult = value),
                      validator: (value) => value == null ? 'Select result' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _gameModeController,
                      enabled: !_isSaving,
                      decoration: _inputDecoration('Game Mode', hint: 'Ranked, Casual'),
                      validator: (value) => value?.trim().isEmpty ?? true ? 'Enter mode' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _scoreController,
                      enabled: !_isSaving,
                      decoration: _inputDecoration('Score', hint: '13-8 or 25-15-10'),
                      validator: (value) => value?.trim().isEmpty ?? true ? 'Enter score' : null,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _isSaving ? null : _saveMatch,
                      child: _isSaving
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                          : const Text('Save Match'),
                    ),
                  ],
                ),
              );
            }

            return const Center(child: CircularProgressIndicator());
          },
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