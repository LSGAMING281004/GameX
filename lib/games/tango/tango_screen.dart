import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import '../../core/models/game_meta.dart';
import 'tango_logic.dart';

class TangoScreen extends StatefulWidget {
  final GameDifficulty difficulty;
  const TangoScreen({super.key, this.difficulty = GameDifficulty.medium});

  @override
  State<TangoScreen> createState() => _TangoScreenState();
}

class _TangoScreenState extends State<TangoScreen> {
  late TangoLogic _logic;
  late GameDifficulty _difficulty;

  @override
  void initState() {
    super.initState();
    _difficulty = widget.difficulty;
    _logic = TangoLogic(difficulty: _difficulty);
  }

  void _onCellTap(int r, int c) {
    setState(() {
      _logic.toggleCell(r, c);
    });
  }

  void _resetGame() {
    setState(() {
      _logic = TangoLogic(difficulty: _difficulty);
    });
  }

  void _changeDifficulty(GameDifficulty d) {
    setState(() {
      _difficulty = d;
      _logic = TangoLogic(difficulty: d);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameLayoutWrapper(
      title: 'Tango',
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
      child: const Text(
        "Fill the grid with Sun and Moon.\nNo more than 2 of the same adjacent.\nEach row/col must be balanced.\n= means same, × means opposite.",
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
      ),
    );
  }

  Widget _buildGrid() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          children: [
            // Grid Background
            Container(
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24, width: 2),
              ),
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
            // Connections Overlay
            _buildConnectionsOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildCell(int r, int c) {
    TangoSymbol sym = _logic.grid[r][c];
    bool isPrefilled = _logic.prefilled[r][c];

    double iconSize = _logic.size <= 4 ? 30 : (_logic.size <= 6 ? 24 : 18);

    return GestureDetector(
      onTap: () => _onCellTap(r, c),
      child: Container(
        decoration: BoxDecoration(
          color: isPrefilled ? Colors.white.withValues(alpha: 0.05) : Colors.transparent,
          border: Border.all(color: Colors.white10, width: 0.5),
        ),
        child: Center(
          child: _getSymbolIcon(sym, iconSize, isPrefilled),
        ),
      ),
    );
  }

  Widget? _getSymbolIcon(TangoSymbol sym, double size, bool isPrefilled) {
    if (sym == TangoSymbol.sun) {
      return Icon(Icons.wb_sunny,
          color: isPrefilled ? Colors.orange : Colors.orangeAccent,
          size: size);
    } else if (sym == TangoSymbol.moon) {
      return Icon(Icons.nightlight_round,
          color: isPrefilled ? Colors.blue : Colors.blueAccent,
          size: size);
    }
    return null;
  }

  Widget _buildConnectionsOverlay() {
    return LayoutBuilder(
      builder: (context, constraints) {
        double cellSize = constraints.maxWidth / _logic.size;
        return Stack(
          children: _logic.connections.map((conn) {
            double x = ((conn.c1 + conn.c2) / 2 + 0.5) * cellSize;
            double y = ((conn.r1 + conn.r2) / 2 + 0.5) * cellSize;

            double badgeSize = _logic.size <= 4 ? 22 : (_logic.size <= 6 ? 20 : 16);
            double fontSize = _logic.size <= 4 ? 14 : (_logic.size <= 6 ? 12 : 10);

            return Positioned(
              left: x - badgeSize / 2,
              top: y - badgeSize / 2,
              child: Container(
                width: badgeSize,
                height: badgeSize,
                decoration: const BoxDecoration(
                  color: Color(0xFF1E1E2C),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    conn.isEquals ? "=" : "×",
                    style: TextStyle(
                      color: conn.isEquals ? Colors.greenAccent : Colors.redAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: fontSize,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildWinMessage() {
    return Column(
      children: [
        const Text("Balanced! Tango Master ☀️🌙",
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
