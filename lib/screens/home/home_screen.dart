import 'package:flutter/material.dart';
import '../../core/config/game_registry.dart';
import '../../core/models/game_meta.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GameX'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select a Game',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Determine number of columns based on width
                    int crossAxisCount = 2;
                    double aspectRatio = 0.85;

                    if (constraints.maxWidth > 800) {
                      crossAxisCount = 4;
                      aspectRatio = 1.0;
                    } else if (constraints.maxWidth > 500) {
                      crossAxisCount = 3;
                      aspectRatio = 0.9;
                    }

                    return GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 20,
                        mainAxisSpacing: 20,
                        childAspectRatio: aspectRatio,
                      ),
                      itemCount: GameRegistry.availableGames.length,
                      itemBuilder: (context, index) {
                        final game = GameRegistry.availableGames[index];
                        return _GameCard(game: game);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  final GameMeta game;

  const _GameCard({required this.game});

  void _showModeSelection(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return _ModeSelectionSheet(game: game);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showModeSelection(context),
        borderRadius: BorderRadius.circular(20),
        splashColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
        highlightColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
        child: Ink(
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
              width: 1.5,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    game.icon,
                    size: 32,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: Text(
                    game.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 4),
                Flexible(
                  child: Text(
                    game.description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      height: 1.2,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeSelectionSheet extends StatefulWidget {
  final GameMeta game;

  const _ModeSelectionSheet({required this.game});

  @override
  State<_ModeSelectionSheet> createState() => _ModeSelectionSheetState();
}

class _ModeSelectionSheetState extends State<_ModeSelectionSheet> {
  GameDifficulty _selectedDifficulty = GameDifficulty.medium;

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

  void _launchGame(GameMode mode) {
    Navigator.pop(context); // Close sheet
    Navigator.pushNamed(
      context,
      widget.game.route,
      arguments: GameRouteArgs(mode: mode, difficulty: _selectedDifficulty),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.game.title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            // Difficulty selector (if supported)
            if (widget.game.supportsDifficulty) ...[
              Text(
                'Difficulty',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: GameDifficulty.values.map((d) {
                  bool isSelected = d == _selectedDifficulty;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: ChoiceChip(
                      label: Text(
                        _difficultyLabel(d),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: isSelected ? Colors.black : _difficultyColor(d),
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: _difficultyColor(d),
                      backgroundColor: _difficultyColor(d).withValues(alpha: 0.15),
                      side: BorderSide(
                        color: _difficultyColor(d).withValues(alpha: 0.4),
                      ),
                      onSelected: (_) {
                        setState(() {
                          _selectedDifficulty = d;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
            ],
            // Mode buttons
            if (widget.game.supportedModes.contains(GameMode.playWithBot))
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.smart_toy),
                label: const Text('Play with Bot', style: TextStyle(fontSize: 16)),
                onPressed: () => _launchGame(GameMode.playWithBot),
              ),
            const SizedBox(height: 12),
            if (widget.game.supportedModes.contains(GameMode.playWithFriend))
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.people),
                label: const Text('Play with Friend', style: TextStyle(fontSize: 16)),
                onPressed: () => _launchGame(GameMode.playWithFriend),
              ),
          ],
        ),
      ),
    );
  }
}
