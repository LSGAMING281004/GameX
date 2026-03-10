import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import 'snake_logic.dart';

class SnakeGameScreen extends StatefulWidget {
  const SnakeGameScreen({super.key});

  @override
  State<SnakeGameScreen> createState() => _SnakeGameScreenState();
}

class _SnakeGameScreenState extends State<SnakeGameScreen> {
  final SnakeGameLogic _logic = SnakeGameLogic();

  @override
  void initState() {
    super.initState();
    _logic.startGame(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _logic.stopGame();
    super.dispose();
  }

  void _resetGame() {
    setState(() {
      _logic.startGame(() {
        if (mounted) setState(() {});
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameLayoutWrapper(
      title: 'Snake Game',
      onReset: _resetGame,
      child: Column(
        children: [
          _buildScoreBoard(),
          const SizedBox(height: 12),
          _buildSnakeGrid(),
          const SizedBox(height: 12),
          _buildControls(),
          if (_logic.isGameOver) _buildGameOverBanner(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildScoreBoard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'Score: ${_logic.score}',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }

  /// Uses LayoutBuilder so the grid is a square that fits the available width.
  Widget _buildSnakeGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double size = constraints.maxWidth.clamp(200.0, 400.0);
        return SizedBox(
          width: size,
          height: size,
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white12, width: 2),
            ),
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: SnakeGameLogic.colCount,
              ),
              itemCount: SnakeGameLogic.rowCount * SnakeGameLogic.colCount,
              itemBuilder: (context, index) {
                if (_logic.snake.contains(index)) {
                  return _buildSnakePart(index == _logic.snake.first);
                } else if (_logic.food == index) {
                  return _buildFood();
                } else {
                  return const SizedBox();
                }
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildSnakePart(bool isHead) {
    return Container(
      margin: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: isHead ? Colors.greenAccent : Colors.green.shade700,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildFood() {
    return Container(
      margin: const EdgeInsets.all(2),
      decoration: const BoxDecoration(
        color: Colors.redAccent,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildControls() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildControlButton(Icons.arrow_upward, SnakeDirection.up),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildControlButton(Icons.arrow_back, SnakeDirection.left),
              const SizedBox(width: 64),
              _buildControlButton(Icons.arrow_forward, SnakeDirection.right),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildControlButton(Icons.arrow_downward, SnakeDirection.down),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton(IconData icon, SnakeDirection direction) {
    return GestureDetector(
      onTap: () => _logic.changeDirection(direction),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 32),
      ),
    );
  }

  Widget _buildGameOverBanner() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            'GAME OVER',
            style: TextStyle(
              color: Colors.redAccent,
              fontSize: 32,
              fontWeight: FontWeight.bold,
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Final Score: ${_logic.score}',
            style: const TextStyle(color: Colors.white, fontSize: 20),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _resetGame,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('RETRY', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
