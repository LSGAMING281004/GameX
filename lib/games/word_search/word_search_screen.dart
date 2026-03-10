import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import 'word_search_logic.dart';

class WordSearchScreen extends StatefulWidget {
  const WordSearchScreen({super.key});

  @override
  State<WordSearchScreen> createState() => _WordSearchScreenState();
}

class _WordSearchScreenState extends State<WordSearchScreen> {
  final WordSearchLogic _logic = WordSearchLogic();
  
  // Dragging state
  Point? _startPoint;
  Point? _currentPoint;
  List<Point> _currentPath = [];

  // Key to find global coordinates of grid elements
  final GlobalKey _gridKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    setState(() {
      _logic.startNewGame();
      _startPoint = null;
      _currentPoint = null;
      _currentPath.clear();
    });
  }

  void _showGameWonDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A3C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'You found them all! 🏆',
          style: TextStyle(color: Colors.yellowAccent, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        content: const Text(
          'Excellent observation skills.',
          style: TextStyle(color: Colors.white70, fontSize: 16),
          textAlign: TextAlign.center,
        ),
        actions: [
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                Navigator.pop(context);
                _startNewGame();
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Text('Play Again', style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Point? _getPointFromLocalOffset(Offset localOffset, double cellSize) {
    int col = (localOffset.dx / cellSize).floor();
    int row = (localOffset.dy / cellSize).floor();

    if (row >= 0 && row < WordSearchLogic.gridSize && col >= 0 && col < WordSearchLogic.gridSize) {
      return Point(row, col);
    }
    return null;
  }

  void _updatePath(Point start, Point current) {
    _currentPath.clear();
    
    int dr = current.row - start.row;
    int dc = current.col - start.col;
    
    // Snap to 8 directions
    if (dr != 0 && dc != 0 && dr.abs() != dc.abs()) {
       // Snap to nearest dominant axis if not a perfect diagonal
       if (dr.abs() > dc.abs()) {
          dc = 0;
       } else {
          dr = 0;
       }
    }

    int stepR = dr == 0 ? 0 : (dr > 0 ? 1 : -1);
    int stepC = dc == 0 ? 0 : (dc > 0 ? 1 : -1);

    int steps = dr.abs() > dc.abs() ? dr.abs() : dc.abs();

    for (int i = 0; i <= steps; i++) {
      _currentPath.add(Point(start.row + stepR * i, start.col + stepC * i));
    }
  }

  Widget _buildGrid(double maxWidth) {
    double cellSize = maxWidth / WordSearchLogic.gridSize;

    return GestureDetector(
      onPanStart: (details) {
         if (_logic.isGameOver) return;
         final point = _getPointFromLocalOffset(details.localPosition, cellSize);
         if (point != null) {
            setState(() {
               _startPoint = point;
               _currentPoint = point;
               _currentPath = [point];
            });
         }
      },
      onPanUpdate: (details) {
         if (_logic.isGameOver || _startPoint == null) return;
         final point = _getPointFromLocalOffset(details.localPosition, cellSize);
         if (point != null && point != _currentPoint) {
            setState(() {
               _currentPoint = point;
               _updatePath(_startPoint!, _currentPoint!);
            });
         }
      },
      onPanEnd: (details) {
         if (_logic.isGameOver || _currentPath.isEmpty) return;
         setState(() {
            bool found = _logic.checkPath(_currentPath);
            if (found && _logic.isGameOver) {
               _showGameWonDialog();
            }
            // Clear drag selection
            _startPoint = null;
            _currentPoint = null;
            _currentPath.clear();
         });
      },
      child: Container(
        width: maxWidth,
        height: maxWidth,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
        ),
        child: Stack(
          children: [
            // Render letters
            GridView.builder(
              key: _gridKey,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: WordSearchLogic.gridSize,
              ),
              itemCount: WordSearchLogic.gridSize * WordSearchLogic.gridSize,
              itemBuilder: (context, index) {
                int r = index ~/ WordSearchLogic.gridSize;
                int c = index % WordSearchLogic.gridSize;
                String letter = _logic.grid[r][c];
                
                Point p = Point(r, c);
                bool isFound = _logic.foundPoints.contains(p) || _logic.wordsToFind.any((wl) => wl.isFound && wl.path.contains(p));
                bool isCurrentDrag = _currentPath.contains(p);

                Color textColor = Colors.white;
                if (isCurrentDrag) {
                   textColor = Colors.black;
                } else if (isFound) {
                   textColor = Colors.greenAccent;
                }

                return Container(
                  decoration: BoxDecoration(
                    color: isCurrentDrag ? Colors.white.withValues(alpha: 0.8) : Colors.transparent,
                    borderRadius: BorderRadius.circular(cellSize / 2),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    letter,
                    style: TextStyle(
                      color: textColor,
                      fontSize: cellSize * 0.5,
                      fontWeight: isFound || isCurrentDrag ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWordList() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: _logic.wordsToFind.map((wl) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: wl.isFound ? Colors.greenAccent.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: wl.isFound ? Colors.greenAccent : Colors.transparent),
          ),
          child: Text(
            wl.word,
            style: TextStyle(
              color: wl.isFound ? Colors.greenAccent : Colors.white70,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              decoration: wl.isFound ? TextDecoration.lineThrough : null,
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final gridMaxWidth = screenWidth > 600 ? 500.0 : screenWidth - 32.0;

    return GameLayoutWrapper(
      title: 'Word Search',
      onReset: _startNewGame,
      child: Column(
        children: [
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: _buildGrid(gridMaxWidth),
          ),
          const SizedBox(height: 30),
          const Text(
            'FIND THESE WORDS',
            style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 2),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: _buildWordList(),
          ),
        ],
      ),
    );
  }
}
