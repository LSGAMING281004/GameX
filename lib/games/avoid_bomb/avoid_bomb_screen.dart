import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import 'avoid_bomb_logic.dart';

class AvoidBombScreen extends StatefulWidget {
  const AvoidBombScreen({super.key});

  @override
  State<AvoidBombScreen> createState() => _AvoidBombScreenState();
}

class _AvoidBombScreenState extends State<AvoidBombScreen> {
  final AvoidBombLogic _logic = AvoidBombLogic();

  void _handleCellTap(int r, int c) {
    setState(() {
      _logic.reveal(r, c);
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
      title: 'Avoid the Bomb',
      onReset: _resetGame,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildInfoBar(),
              const SizedBox(height: 30),
              _buildGrid(),
              const SizedBox(height: 40),
              if (_logic.isGameOver || _logic.isWin) _buildStatusMessage(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildInfoCard("Safe Tiles Left", ((AvoidBombLogic.gridSize * AvoidBombLogic.gridSize - AvoidBombLogic.bombCount) - _logic.safeCellsRevealed).toString()),
        const SizedBox(width: 20),
        _buildInfoCard("Bombs", AvoidBombLogic.bombCount.toString()),
      ],
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A3C),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            children: List.generate(AvoidBombLogic.gridSize, (r) {
              return Expanded(
                child: Row(
                  children: List.generate(AvoidBombLogic.gridSize, (c) {
                    return Expanded(child: _buildCell(r, c));
                  }),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildCell(int r, int c) {
    bool isRevealed = _logic.revealedGrid[r][c];
    bool isBomb = _logic.bombGrid[r][c];

    return GestureDetector(
      onTap: () => _handleCellTap(r, c),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: isRevealed 
              ? (isBomb ? Colors.redAccent.withValues(alpha: 0.8) : Colors.greenAccent.withValues(alpha: 0.2))
              : Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isRevealed 
                ? (isBomb ? Colors.red : Colors.greenAccent.withValues(alpha: 0.5))
                : Colors.white10,
          ),
        ),
        child: Center(
          child: isRevealed 
              ? Icon(
                  isBomb ? Icons.dangerous : Icons.check_circle_outline,
                  color: isBomb ? Colors.white : Colors.greenAccent,
                  size: 20,
                )
              : const Text("?", style: TextStyle(color: Colors.white24, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildStatusMessage() {
    String message = _logic.isWin ? "You Won! 🎉" : "Boom! Game Over 💣";
    Color color = _logic.isWin ? Colors.greenAccent : Colors.redAccent;

    return Column(
      children: [
        Text(message, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _resetGame,
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          child: const Text("Play Again"),
        ),
      ],
    );
  }
}
