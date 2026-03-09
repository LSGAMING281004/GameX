import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import 'zip_logic.dart';
import 'dart:math';

class ZipScreen extends StatefulWidget {
  const ZipScreen({super.key});

  @override
  State<ZipScreen> createState() => _ZipScreenState();
}

class _ZipScreenState extends State<ZipScreen> {
  final ZipLogic _logic = ZipLogic();

  void _handleCellTap(int r, int c) {
    setState(() {
      _logic.addCell(r, c);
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
      title: 'Zip',
      onReset: _resetGame,
      child: Center(
        child: Padding(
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
        "Connect numbers 1 → 2 → 3...\nCover every cell to win!",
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
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A3C),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 15, offset: const Offset(0, 8))
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              double cellSize = constraints.maxWidth / _logic.size;
              return Stack(
                children: [
                  // Path Lines
                  _buildPathLines(cellSize),
                  // Cells
                  GridView.builder(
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
                ],
              );
            }
          ),
        ),
      ),
    );
  }

  Widget _buildCell(int r, int c) {
    int val = _logic.grid[r][c];
    bool inPath = _logic.path.contains(Point(r, c));
    bool isLast = _logic.path.isNotEmpty && _logic.path.last == Point(r, c);
    
    return GestureDetector(
      onTap: () => _handleCellTap(r, c),
      child: Center(
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isLast 
                ? Theme.of(context).colorScheme.primary 
                : (inPath ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.3) : Colors.transparent),
            shape: BoxShape.circle,
            border: val > 0 ? Border.all(color: Colors.white, width: 2) : null,
          ),
          child: Center(
            child: val > 0 
                ? Text(val.toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))
                : (inPath ? Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle)) : null),
          ),
        ),
      ),
    );
  }

  Widget _buildPathLines(double cellSize) {
    if (_logic.path.length < 2) return const SizedBox.shrink();
    
    return CustomPaint(
      painter: PathPainter(
        path: _logic.path,
        cellSize: cellSize,
        color: Theme.of(context).colorScheme.primary,
      ),
      child: Container(),
    );
  }

  Widget _buildWinMessage() {
    return Column(
      children: [
        const Text("Grid Clean!", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.greenAccent)),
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

class PathPainter extends CustomPainter {
  final List<Point<int>> path;
  final double cellSize;
  final Color color;

  PathPainter({required this.path, required this.cellSize, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final drawingPath = Path();
    
    if (path.isNotEmpty) {
      drawingPath.moveTo(
        path[0].y * cellSize + cellSize / 2,
        path[0].x * cellSize + cellSize / 2,
      );
      
      for (int i = 1; i < path.length; i++) {
        drawingPath.lineTo(
          path[i].y * cellSize + cellSize / 2,
          path[i].x * cellSize + cellSize / 2,
        );
      }
    }

    canvas.drawPath(drawingPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
