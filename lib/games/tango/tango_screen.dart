import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import 'tango_logic.dart';

class TangoScreen extends StatefulWidget {
  const TangoScreen({super.key});

  @override
  State<TangoScreen> createState() => _TangoScreenState();
}

class _TangoScreenState extends State<TangoScreen> {
  final TangoLogic _logic = TangoLogic();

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
      title: 'Tango',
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
        "Fill the grid with Sun and Moon.\nNo more than 2 of the same adjacent.\nEach row/col must be balanced.",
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
    
    return GestureDetector(
      onTap: () => _onCellTap(r, c),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white10, width: 0.5),
        ),
        child: Center(
          child: _getSymbolIcon(sym),
        ),
      ),
    );
  }

  Widget? _getSymbolIcon(TangoSymbol sym) {
    if (sym == TangoSymbol.sun) {
      return const Icon(Icons.wb_sunny, color: Colors.orangeAccent, size: 24);
    } else if (sym == TangoSymbol.moon) {
      return const Icon(Icons.nightlight_round, color: Colors.blueAccent, size: 24);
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
            
            return Positioned(
              left: x - 10,
              top: y - 10,
              child: Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  color: Color(0xFF1E1E2C),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    conn.isEquals ? "=" : "x",
                    style: TextStyle(
                      color: conn.isEquals ? Colors.greenAccent : Colors.redAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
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
    return const Column(
      children: [
        Text("Balanced! Tango Master ☀️🌙", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.greenAccent)),
        SizedBox(height: 20),
      ],
    );
  }
}
