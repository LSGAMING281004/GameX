import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import '../../core/models/game_meta.dart';
import 'minesweeper_logic.dart';

class MinesweeperScreen extends StatefulWidget {
  final GameDifficulty difficulty;
  const MinesweeperScreen({super.key, this.difficulty = GameDifficulty.medium});

  @override
  State<MinesweeperScreen> createState() => _MinesweeperScreenState();
}

class _MinesweeperScreenState extends State<MinesweeperScreen> {
  late MinesweeperLogic _logic;
  late GameDifficulty _difficulty;
  bool _flagMode = false;

  @override
  void initState() {
    super.initState();
    _difficulty = widget.difficulty;
    _logic = MinesweeperLogic(difficulty: _difficulty);
  }

  void _onCellTap(int r, int c) {
    setState(() {
      if (_flagMode) {
        _logic.toggleFlag(r, c);
      } else {
        _logic.reveal(r, c);
      }
    });
  }

  void _onCellLongPress(int r, int c) {
    setState(() {
      _logic.toggleFlag(r, c);
    });
  }

  void _resetGame() {
    setState(() {
      _logic = MinesweeperLogic(difficulty: _difficulty);
      _flagMode = false;
    });
  }

  void _changeDifficulty(GameDifficulty d) {
    setState(() {
      _difficulty = d;
      _logic = MinesweeperLogic(difficulty: d);
      _flagMode = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameLayoutWrapper(
      title: 'Minesweeper',
      onReset: _resetGame,
      difficulty: _difficulty,
      onDifficultyChanged: _changeDifficulty,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildStatusBar(),
              const SizedBox(height: 16),
              _buildGrid(),
              const SizedBox(height: 20),
              _buildControls(),
              const SizedBox(height: 20),
              if (_logic.isGameOver) _buildLoseMessage(),
              if (_logic.isWin) _buildWinMessage(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Row(
            children: [
              const Icon(Icons.flag, color: Colors.redAccent, size: 20),
              const SizedBox(width: 6),
              Text(
                '${_logic.remainingMines}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          Text(
            '${_logic.rows}×${_logic.cols}',
            style: const TextStyle(color: Colors.white54, fontSize: 14),
          ),
          Row(
            children: [
              Icon(
                _flagMode ? Icons.flag : Icons.touch_app,
                color: _flagMode ? Colors.orangeAccent : Colors.white54,
                size: 20,
              ),
              const SizedBox(width: 6),
              Text(
                _flagMode ? 'Flag' : 'Dig',
                style: TextStyle(
                  color: _flagMode ? Colors.orangeAccent : Colors.white54,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 500),
      child: AspectRatio(
        aspectRatio: _logic.cols / _logic.rows,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A3C),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white24, width: 2),
          ),
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _logic.cols,
            ),
            itemCount: _logic.rows * _logic.cols,
            itemBuilder: (context, index) {
              int r = index ~/ _logic.cols;
              int c = index % _logic.cols;
              return _buildCell(r, c);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCell(int r, int c) {
    bool isRevealed = _logic.revealed[r][c];
    bool isFlagged = _logic.flagged[r][c];
    bool isMine = _logic.mines[r][c];
    int count = _logic.adjacentCounts[r][c];

    Color cellColor;
    Widget? content;

    if (isRevealed) {
      if (isMine) {
        cellColor = Colors.red.withValues(alpha: 0.4);
        content = const Icon(Icons.dangerous, color: Colors.redAccent, size: 18);
      } else {
        cellColor = Colors.white.withValues(alpha: 0.05);
        if (count > 0) {
          content = Text(
            count.toString(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: _numberColor(count),
            ),
          );
        }
      }
    } else {
      cellColor = Theme.of(context).colorScheme.primary.withValues(alpha: 0.15);
      if (isFlagged) {
        content = const Icon(Icons.flag, color: Colors.redAccent, size: 16);
      }
    }

    return GestureDetector(
      onTap: () => _onCellTap(r, c),
      onLongPress: () => _onCellLongPress(r, c),
      child: Container(
        decoration: BoxDecoration(
          color: cellColor,
          border: Border.all(color: Colors.white10, width: 0.5),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Center(child: content),
      ),
    );
  }

  Color _numberColor(int count) {
    switch (count) {
      case 1:
        return Colors.blueAccent;
      case 2:
        return Colors.greenAccent;
      case 3:
        return Colors.redAccent;
      case 4:
        return Colors.purpleAccent;
      case 5:
        return Colors.orangeAccent;
      case 6:
        return Colors.tealAccent;
      case 7:
        return Colors.pinkAccent;
      default:
        return Colors.white;
    }
  }

  Widget _buildControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ElevatedButton.icon(
          onPressed: () {
            setState(() {
              _flagMode = !_flagMode;
            });
          },
          icon: Icon(_flagMode ? Icons.flag : Icons.touch_app),
          label: Text(_flagMode ? 'FLAG MODE' : 'DIG MODE'),
          style: ElevatedButton.styleFrom(
            backgroundColor: _flagMode ? Colors.orangeAccent : Theme.of(context).cardTheme.color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }

  Widget _buildLoseMessage() {
    return Column(
      children: [
        const Text("💥 Boom! Mine hit!",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.redAccent)),
        const SizedBox(height: 15),
        ElevatedButton(
          onPressed: _resetGame,
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          child: const Text("Try Again"),
        ),
      ],
    );
  }

  Widget _buildWinMessage() {
    return Column(
      children: [
        const Text("🎉 All clear! Mine Expert!",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.greenAccent)),
        const SizedBox(height: 15),
        ElevatedButton(
          onPressed: _resetGame,
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          child: const Text("Next Round"),
        ),
      ],
    );
  }
}
