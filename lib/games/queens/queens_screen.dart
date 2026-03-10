import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import '../../core/models/game_meta.dart';
import 'queens_logic.dart';

class QueensScreen extends StatefulWidget {
  final GameDifficulty difficulty;
  const QueensScreen({super.key, this.difficulty = GameDifficulty.medium});

  @override
  State<QueensScreen> createState() => _QueensScreenState();
}

class _QueensScreenState extends State<QueensScreen> {
  late QueensLogic _logic;
  late GameDifficulty _difficulty;

  static const List<Color> _regionColors = [
    Color(0x4DA855F7), // purple
    Color(0x4D3B82F6), // blue
    Color(0x4D22C55E), // green
    Color(0x4DF97316), // orange
    Color(0x4DEF4444), // red
    Color(0x4D14B8A6), // teal
    Color(0x4D6366F1), // indigo
    Color(0x4D78716C), // stone
    Color(0x4DEC4899), // pink
  ];

  @override
  void initState() {
    super.initState();
    _difficulty = widget.difficulty;
    _logic = QueensLogic(difficulty: _difficulty);
  }

  void _onCellTap(int r, int c) {
    setState(() {
      _logic.toggleCell(r, c);
    });
  }

  void _resetGame() {
    setState(() {
      _logic = QueensLogic(difficulty: _difficulty);
    });
  }

  void _changeDifficulty(GameDifficulty d) {
    setState(() {
      _difficulty = d;
      _logic = QueensLogic(difficulty: d);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameLayoutWrapper(
      title: 'Queens',
      onReset: _resetGame,
      difficulty: _difficulty,
      onDifficultyChanged: _changeDifficulty,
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
      child: Text(
        "Place one crown in each row, column, and color region.\nNo crowns can touch, even diagonally.\n${_logic.size}×${_logic.size} grid with ${_logic.size} regions.",
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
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

    Color regionColor = _regionColors[regionId % _regionColors.length];

    // Determine borders - thicker borders between different regions
    BorderSide borderFor(int nr, int nc) {
      if (nr < 0 || nr >= _logic.size || nc < 0 || nc >= _logic.size) {
        return BorderSide.none;
      }
      if (_logic.regions[nr][nc] != regionId) {
        return const BorderSide(color: Colors.white38, width: 2);
      }
      return const BorderSide(color: Colors.white10, width: 0.5);
    }

    double iconSize = _logic.size <= 5 ? 28 : (_logic.size <= 7 ? 22 : 16);

    return GestureDetector(
      onTap: () => _onCellTap(r, c),
      child: Container(
        decoration: BoxDecoration(
          color: regionColor,
          border: Border(
            top: borderFor(r - 1, c),
            bottom: borderFor(r + 1, c),
            left: borderFor(r, c - 1),
            right: borderFor(r, c + 1),
          ),
        ),
        child: Center(
          child: _getCellChild(val, iconSize),
        ),
      ),
    );
  }

  Widget? _getCellChild(int val, double iconSize) {
    if (val == 1) {
      return Icon(Icons.workspace_premium, color: Colors.amber, size: iconSize);
    } else if (val == 2) {
      return Text("X",
          style: TextStyle(
              color: Colors.white24,
              fontWeight: FontWeight.bold,
              fontSize: iconSize * 0.6));
    }
    return null;
  }

  Widget _buildWinMessage() {
    return Column(
      children: [
        const Text("Solved! Logic Queen 👑",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.greenAccent)),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _resetGame,
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          child: const Text("Next Puzzle"),
        ),
      ],
    );
  }
}
