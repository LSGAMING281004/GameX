import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import 'game2048_logic.dart';

class Game2048Screen extends StatefulWidget {
  const Game2048Screen({super.key});

  @override
  State<Game2048Screen> createState() => _Game2048ScreenState();
}

class _Game2048ScreenState extends State<Game2048Screen> {
  final Game2048Logic _logic = Game2048Logic();

  void _handleSwipe(Direction dir) {
    setState(() {
      _logic.move(dir);
    });
  }

  void _resetGame() {
    setState(() {
      _logic.initGame();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameLayoutWrapper(
      title: '2048',
      onReset: _resetGame,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildHeader(),
              const SizedBox(height: 30),
              _buildGestureDetector(_buildGrid()),
              const SizedBox(height: 30),
              _buildControls(),
              if (_logic.isGameOver) _buildGameOver(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("2048", style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white)),
            Text("Join the numbers!", style: TextStyle(color: Colors.white.withValues(alpha: 0.7))),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            children: [
              const Text("SCORE", style: TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 1.5)),
              Text(_logic.score.toString(), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGestureDetector(Widget child) {
    return GestureDetector(
      onVerticalDragEnd: (details) {
        if (details.primaryVelocity! < -100) _handleSwipe(Direction.up);
        if (details.primaryVelocity! > 100) _handleSwipe(Direction.down);
      },
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity! < -100) _handleSwipe(Direction.left);
        if (details.primaryVelocity! > 100) _handleSwipe(Direction.right);
      },
      child: child,
    );
  }

  Widget _buildGrid() {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A3C),
          borderRadius: BorderRadius.circular(15),
        ),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: 16,
          itemBuilder: (context, index) {
            int r = index ~/ 4;
            int c = index % 4;
            int value = _logic.grid[r][c];
            return _buildTile(value);
          },
        ),
      ),
    );
  }

  Widget _buildTile(int value) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: _getTileColor(value),
        borderRadius: BorderRadius.circular(8),
        boxShadow: value > 0 ? [BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, 2))] : [],
      ),
      child: Center(
        child: value == 0 
            ? null 
            : Text(
                value.toString(),
                style: TextStyle(
                  fontSize: value < 100 ? 28 : (value < 1000 ? 22 : 18),
                  fontWeight: FontWeight.bold,
                  color: value <= 4 ? Colors.black87 : Colors.white,
                ),
              ),
      ),
    );
  }

  Color _getTileColor(int value) {
    switch (value) {
      case 0: return const Color(0xFF1E1E2C);
      case 2: return const Color(0xFFEEE4DA);
      case 4: return const Color(0xFFEDE0C8);
      case 8: return const Color(0xFFF2B179);
      case 16: return const Color(0xFFF59563);
      case 32: return const Color(0xFFF67C5F);
      case 64: return const Color(0xFFF65E3B);
      case 128: return const Color(0xFFEDCF72);
      case 256: return const Color(0xFFEDCC61);
      case 512: return const Color(0xFFEDC850);
      case 1024: return const Color(0xFFEDC53F);
      case 2048: return const Color(0xFFEDC22E);
      default: return const Color(0xFF3C3A32);
    }
  }

  Widget _buildControls() {
    return Text(
      "Swipe or use arrow buttons to move tiles.",
      style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 13),
    );
  }

  Widget _buildGameOver() {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          const Text("Game Over!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 10),
          ElevatedButton(onPressed: _resetGame, child: const Text("Try Again")),
        ],
      ),
    );
  }
}
