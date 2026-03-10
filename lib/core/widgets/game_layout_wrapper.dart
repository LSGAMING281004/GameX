import 'package:flutter/material.dart';
import '../models/game_meta.dart';
import '../config/game_registry.dart';

class GameLayoutWrapper extends StatelessWidget {
  final String title;
  final Widget child;
  final VoidCallback? onReset;
  final List<Widget>? actions;
  final GameDifficulty? difficulty;
  final ValueChanged<GameDifficulty>? onDifficultyChanged;

  const GameLayoutWrapper({
    super.key,
    required this.title,
    required this.child,
    this.onReset,
    this.actions,
    this.difficulty,
    this.onDifficultyChanged,
  });

  String _difficultyLabel(GameDifficulty d) {
    switch (d) {
      case GameDifficulty.easy:
        return 'Easy';
      case GameDifficulty.medium:
        return 'Medium';
      case GameDifficulty.hard:
        return 'Hard';
    }
  }

  Color _difficultyColor(GameDifficulty d) {
    switch (d) {
      case GameDifficulty.easy:
        return Colors.greenAccent;
      case GameDifficulty.medium:
        return Colors.orangeAccent;
      case GameDifficulty.hard:
        return Colors.redAccent;
    }
  }

  void _showRulesDialog(BuildContext context, String rules) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A3C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.menu_book, color: Color(0xFF6C63FF)),
            const SizedBox(width: 10),
            Text('How to Play', style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(
            rules,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.5,
                  fontSize: 16,
                ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it!', style: TextStyle(color: Color(0xFF6C63FF), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Attempt to find the game meta by title to get the rules
    final gameMeta = GameRegistry.availableGames.cast<GameMeta?>().firstWhere(
          (g) => g?.title == title,
          orElse: () => null,
    );
    final String rules = gameMeta?.rules ?? '';

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          title, 
          style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (rules.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 4.0),
              child: IconButton(
                icon: const Icon(Icons.help_outline),
                tooltip: 'How to Play',
                onPressed: () => _showRulesDialog(context, rules),
              ),
            ),
          if (difficulty != null && onDifficultyChanged != null)
            PopupMenuButton<GameDifficulty>(
              initialValue: difficulty,
              onSelected: onDifficultyChanged,
              tooltip: 'Change Difficulty',
              icon: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _difficultyColor(difficulty!).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _difficultyColor(difficulty!).withValues(alpha: 0.5)),
                ),
                child: Text(
                  _difficultyLabel(difficulty!),
                  style: TextStyle(
                    color: _difficultyColor(difficulty!),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              itemBuilder: (context) => GameDifficulty.values.map((d) {
                return PopupMenuItem<GameDifficulty>(
                  value: d,
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: _difficultyColor(d),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(_difficultyLabel(d)),
                      if (d == difficulty) ...[
                        const Spacer(),
                        Icon(Icons.check, color: _difficultyColor(d), size: 18),
                      ],
                    ],
                  ),
                );
              }).toList(),
            ),
          if (onReset != null)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Reset Game',
                onPressed: onReset,
              ),
            ),
          ...?actions,
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).scaffoldBackgroundColor,
              const Color(0xFF14141E), // Slightly darker shade for depth
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: child,
          ),
        ),
      ),
    );
  }
}
