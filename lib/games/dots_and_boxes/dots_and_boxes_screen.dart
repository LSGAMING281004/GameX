import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import 'dots_and_boxes_logic.dart';

class DotsAndBoxesScreen extends StatefulWidget {
  const DotsAndBoxesScreen({super.key});

  @override
  State<DotsAndBoxesScreen> createState() => _DotsAndBoxesScreenState();
}

class _DotsAndBoxesScreenState extends State<DotsAndBoxesScreen> {
  final DotsAndBoxesLogic _logic = DotsAndBoxesLogic();
  bool _isBotThinking = false;

  void _handleEdgeTap(bool isHorizontal, int r, int c) async {
    if (!_logic.isPlayer1Turn || _isBotThinking || _logic.isGameOver()) {
      return;
    }

    bool moved = false;
    setState(() {
      moved = _logic.makeMove(isHorizontal, r, c);
    });

    if (moved && !_logic.isPlayer1Turn && !_logic.isGameOver()) {
      setState(() {
        _isBotThinking = true;
      });

      await Future.delayed(const Duration(milliseconds: 800));

      if (mounted) {
        setState(() {
          _logic.makeBotMove();
          _isBotThinking = false;
        });
      }
    }
  }

  void _resetGame() {
    setState(() {
      _logic.initGame();
      _isBotThinking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameLayoutWrapper(
      title: 'Dots and Boxes',
      onReset: _resetGame,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildScoreBoard(),
              const SizedBox(height: 40),
              _buildGameGrid(),
              const SizedBox(height: 40),
              if (_logic.isGameOver()) _buildWinMessage(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScoreBoard() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatCard("YOU", _logic.player1Score.toString(), Colors.blueAccent, _logic.isPlayer1Turn),
        _buildStatCard("BOT", _logic.player2Score.toString(), Colors.redAccent, !_logic.isPlayer1Turn),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: isActive ? color : Colors.transparent, width: 2),
      ),
      child: Column(
        children: [
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildGameGrid() {
    const double dotSize = 12.0;
    const double cellSize = 50.0;
    const double lineWidth = 6.0;

    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(DotsAndBoxesLogic.rows * 2 + 1, (r) {
          if (r % 2 == 0) {
            // Row with dots and horizontal lines
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(DotsAndBoxesLogic.cols * 2 + 1, (c) {
                if (c % 2 == 0) {
                  // Dot
                  return Container(
                    width: dotSize,
                    height: dotSize,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  );
                } else {
                  // Horizontal Edge
                  int rowIdx = r ~/ 2;
                  int colIdx = c ~/ 2;
                  bool isFilled = _logic.horizontalEdges[rowIdx][colIdx];
                  return GestureDetector(
                    onTap: () => _handleEdgeTap(true, rowIdx, colIdx),
                    child: Container(
                      width: cellSize,
                      height: dotSize, // Makes it easier to tap
                      color: Colors.transparent,
                      alignment: Alignment.center,
                      child: Container(
                        width: cellSize,
                        height: lineWidth,
                        decoration: BoxDecoration(
                          color: isFilled ? Colors.white70 : Colors.white10,
                          borderRadius: BorderRadius.circular(lineWidth / 2),
                        ),
                      ),
                    ),
                  );
                }
              }),
            );
          } else {
            // Row with vertical lines and boxes
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(DotsAndBoxesLogic.cols * 2 + 1, (c) {
                if (c % 2 == 0) {
                  // Vertical Edge
                  int rowIdx = r ~/ 2;
                  int colIdx = c ~/ 2;
                  bool isFilled = _logic.verticalEdges[rowIdx][colIdx];
                  return GestureDetector(
                    onTap: () => _handleEdgeTap(false, rowIdx, colIdx),
                    child: Container(
                      width: dotSize, // Makes it easier to tap
                      height: cellSize,
                      color: Colors.transparent,
                      alignment: Alignment.center,
                      child: Container(
                        width: lineWidth,
                        height: cellSize,
                        decoration: BoxDecoration(
                          color: isFilled ? Colors.white70 : Colors.white10,
                          borderRadius: BorderRadius.circular(lineWidth / 2),
                        ),
                      ),
                    ),
                  );
                } else {
                  // Box
                  int rowIdx = r ~/ 2;
                  int colIdx = c ~/ 2;
                  int? owner = _logic.boxes[rowIdx][colIdx];
                  return Container(
                    width: cellSize,
                    height: cellSize,
                    decoration: BoxDecoration(
                      color: owner == null 
                          ? Colors.transparent 
                          : (owner == 1 ? Colors.blueAccent : Colors.redAccent).withValues(alpha: 0.3),
                    ),
                    child: owner != null 
                        ? Center(
                            child: Text(
                              owner == 1 ? "P" : "B", // Player vs Bot
                              style: TextStyle(
                                fontWeight: FontWeight.bold, 
                                color: owner == 1 ? Colors.blueAccent : Colors.redAccent,
                              ),
                            ),
                          )
                        : null,
                  );
                }
              }),
            );
          }
        }),
      ),
    );
  }

  Widget _buildWinMessage() {
    String winner;
    if (_logic.player1Score > _logic.player2Score) {
      winner = "You Won! 🎉";
    } else if (_logic.player2Score > _logic.player1Score) {
      winner = "Bot Won! 🤖";
    } else {
      winner = "It's a Draw! 🤝";
    }

    return Column(
      children: [
        Text(winner, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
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
