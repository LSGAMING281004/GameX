import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import 'queens_logic.dart';

class QueensScreen extends StatefulWidget {
  const QueensScreen({super.key});

  @override
  State<QueensScreen> createState() => _QueensScreenState();
}

class _QueensScreenState extends State<QueensScreen> {
  final QueensLogic _logic = QueensLogic();

  void _onCellTap(int r, int c) {
    setState(() {
      _logic.toggleCell(r, c);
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
      title: 'Queens',
      onReset: _resetGame,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildInstructions(),
              const SizedBox(height: 30),
              _buildGrid(),
              const SizedBox(height: 40),
              if (_logic.isGameOver) _buildWinMessage(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInstructions() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Text(
        "Place one crown in each row, column, and color region.\nNo crowns can touch, even diagonally.",
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
      ),
    );
  }

  Widget _buildGrid() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24, width: 2),
      ),
      child: AspectRatio(
        aspectRatio: 1,
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: _logic.size,
          ),
          itemCount: _logic.size * _logic.size,
          itemBuilder: (context, index) {
            int r = index ~/ _logic.size;
            int c = index % _logic.size;
            return _buildCell(r, c);
          },
        ),
      ),
    );
  }

  Widget _buildCell(int r, int c) {
    int val = _logic.grid[r][c];
    int regionId = _logic.regions[r][c];
    
    // Choose color based on regionId
    final colors = [
      Colors.purple.withValues(alpha: 0.3),
      Colors.blue.withValues(alpha: 0.3),
      Colors.green.withValues(alpha: 0.3),
      Colors.orange.withValues(alpha: 0.3),
      Colors.red.withValues(alpha: 0.3),
      Colors.teal.withValues(alpha: 0.3),
      Colors.indigo.withValues(alpha: 0.3),
      Colors.brown.withValues(alpha: 0.3),
    ];
    Color regionColor = colors[regionId % colors.length];

    return GestureDetector(
      onTap: () => _onCellTap(r, c),
      child: Container(
        decoration: BoxDecoration(
          color: regionColor,
          border: Border.all(color: Colors.white10, width: 0.5),
        ),
        child: Center(
          child: _getCellChild(val),
        ),
      ),
    );
  }

  Widget? _getCellChild(int val) {
    if (val == 1) {
      return Icon(Icons.workspace_premium, color: Colors.amber, size: 28);
    } else if (val == 2) {
      return const Text("X", style: TextStyle(color: Colors.white24, fontWeight: FontWeight.bold));
    }
    return null;
  }

  Widget _buildWinMessage() {
    return Column(
      children: [
        const Text("Solved! Logic Queen 👑", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.greenAccent)),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _resetGame,
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          child: const Text("Next Level"),
        ),
      ],
    );
  }
}
