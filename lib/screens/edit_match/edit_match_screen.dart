import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/match/match_bloc.dart';
import '../../bloc/match/match_event.dart';
import '../../bloc/match/match_state.dart';
import '../../bloc/game/game_bloc.dart';
import '../../bloc/game/game_state.dart';
import '../../models/match.dart';

class EditMatchScreen extends StatefulWidget {
  final Match match;

  const EditMatchScreen({super.key, required this.match});

  @override
  State<EditMatchScreen> createState() => _EditMatchScreenState();
}

class _EditMatchScreenState extends State<EditMatchScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _gameModeController;
  late final TextEditingController _scoreController;

  late String _selectedGameId;
  late String _selectedResult;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _gameModeController = TextEditingController(text: widget.match.mode);
    _scoreController = TextEditingController(text: widget.match.score);
    _selectedGameId = widget.match.gameId;
    _selectedResult = widget.match.isWin ? 'win' : 'loss';
  }

  @override
  void dispose() {
    _gameModeController.dispose();
    _scoreController.dispose();
    super.dispose();
  }

  Future<void> _saveMatch() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final updatedMatch = widget.match.copyWith(
      gameId: _selectedGameId,
      isWin: _selectedResult == 'win',
      mode: _gameModeController.text.trim(),
      score: _scoreController.text.trim(),
    );

    context.read<MatchBloc>().add(UpdateMatch(updatedMatch));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MatchBloc, MatchState>(
      listener: (context, state) async {
        if (state is MatchUpdated) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Match updated!'), backgroundColor: Colors.green),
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
        appBar: AppBar(title: const Text('Edit Match')),
        body: BlocBuilder<GameBloc, GameState>(
          builder: (context, gameState) {
            if (gameState is! GameLoaded) {
              return const Center(child: CircularProgressIndicator());
            }

            return Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _selectedGameId,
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
                    onChanged: _isSaving ? null : (value) => setState(() => _selectedGameId = value!),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedResult,
                    decoration: _inputDecoration('Result'),
                    items: const [
                      DropdownMenuItem(value: 'win', child: Text('Win')),
                      DropdownMenuItem(value: 'loss', child: Text('Loss')),
                    ],
                    onChanged: _isSaving ? null : (value) => setState(() => _selectedResult = value!),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _gameModeController,
                    enabled: !_isSaving,
                    decoration: _inputDecoration('Game Mode'),
                    validator: (value) => value?.trim().isEmpty ?? true ? 'Enter mode' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _scoreController,
                    enabled: !_isSaving,
                    decoration: _inputDecoration('Score'),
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
                        : const Text('Update Match'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}