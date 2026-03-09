import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import 'lights_out_logic.dart';

class LightsOutScreen extends StatefulWidget {
  const LightsOutScreen({super.key});

  @override
  State<LightsOutScreen> createState() => _LightsOutScreenState();
}

class _LightsOutScreenState extends State<LightsOutScreen> {
  final LightsOutLogic _logic = LightsOutLogic();

  void _handleCellTap(int r, int c) {
    setState(() {
      _logic.toggle(r, c);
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
      title: 'Lights Out',
      onReset: _resetGame,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildHeader(),
              const SizedBox(height: 40),
              _buildGrid(),
              const SizedBox(height: 40),
              if (_logic.isSolved) _buildWinMessage(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Text(
          "Goal: Turn off all lights",
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            "Moves: ${_logic.moves}",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
      ],
    );
  }

  Widget _buildGrid() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A3C),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: List.generate(LightsOutLogic.gridSize, (r) {
              return Expanded(
                child: Row(
                  children: List.generate(LightsOutLogic.gridSize, (c) {
                    return Expanded(
                      child: _buildCell(r, c),
                    );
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
    final isOn = _logic.grid[r][c];

    return GestureDetector(
      onTap: () => _handleCellTap(r, c),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isOn ? const Color(0xFFFFD700) : const Color(0xFF1E1E2C),
          borderRadius: BorderRadius.circular(8),
          boxShadow: isOn
              ? [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.4),
                    blurRadius: 10,
                    spreadRadius: 2,
                  )
                ]
              : [],
          border: Border.all(
            color: isOn ? Colors.white : Colors.white10,
            width: 1,
          ),
        ),
        child: Center(
          child: Icon(
            isOn ? Icons.lightbulb : Icons.lightbulb_outline,
            color: isOn ? Colors.black87 : Colors.white24,
            size: 24,
          ),
        ),
      ),
    );
  }

  Widget _buildWinMessage() {
    return Column(
      children: [
        const Text(
          "Perfect! All lights out! 💡",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
        ),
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
