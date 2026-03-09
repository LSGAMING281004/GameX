import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import 'puzzle15_logic.dart';

class Puzzle15Screen extends StatefulWidget {
  const Puzzle15Screen({super.key});

  @override
  State<Puzzle15Screen> createState() => _Puzzle15ScreenState();
}

class _Puzzle15ScreenState extends State<Puzzle15Screen> {
  final Puzzle15Logic _logic = Puzzle15Logic();

  void _handleTileTap(int index) {
    setState(() {
      _logic.moveTile(index);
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
      title: '15 Puzzle',
      onReset: _resetGame,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildStatsRow(),
              const SizedBox(height: 30),
              _buildGrid(),
              const SizedBox(height: 40),
              if (_logic.isSolved) _buildWinMessage(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildStatCard("Moves", _logic.moves.toString()),
        const SizedBox(width: 20),
        _buildStatCard("Status", _logic.isSolved ? "Solved! 🎉" : "Solving..."),
      ],
    );
  }

  Widget _buildStatCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A3C),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            )
          ],
        ),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: 16,
          itemBuilder: (context, index) {
            final tileValue = _logic.tiles[index];
            if (tileValue == 0) return const SizedBox.shrink();

            return _buildTile(index, tileValue);
          },
        ),
      ),
    );
  }

  Widget _buildTile(int index, int value) {
    return GestureDetector(
      onTap: () => _handleTileTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF6C63FF),
              const Color(0xFF6C63FF).withValues(alpha: 0.7),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Center(
          child: Text(
            value.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWinMessage() {
    return Column(
      children: [
        const Text(
          "Amazing Work!",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _resetGame,
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          child: const Text("New Game"),
        ),
      ],
    );
  }
}
