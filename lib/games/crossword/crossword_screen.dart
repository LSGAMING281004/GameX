import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import '../../core/models/game_meta.dart';
import 'crossword_logic.dart';

class CrosswordScreen extends StatefulWidget {
  final GameDifficulty difficulty;
  const CrosswordScreen({super.key, this.difficulty = GameDifficulty.medium});

  @override
  State<CrosswordScreen> createState() => _CrosswordScreenState();
}

class _CrosswordScreenState extends State<CrosswordScreen> {
  late CrosswordLogic _logic;
  late GameDifficulty _difficulty;
  int? _selectedRow;
  int? _selectedCol;

  @override
  void initState() {
    super.initState();
    _difficulty = widget.difficulty;
    _logic = CrosswordLogic(difficulty: _difficulty);
  }

  void _onCellTap(int r, int c) {
    if (_logic.solutionGrid[r][c] == null) return;
    setState(() {
      _selectedRow = r;
      _selectedCol = c;
    });
  }

  void _onLetterInput(String letter) {
    if (_selectedRow == null || _selectedCol == null) return;
    setState(() {
      _logic.setCell(_selectedRow!, _selectedCol!, letter);
      // Auto-advance to next cell
      _advanceSelection();
    });
  }

  void _onDelete() {
    if (_selectedRow == null || _selectedCol == null) return;
    setState(() {
      _logic.clearCell(_selectedRow!, _selectedCol!);
    });
  }

  void _advanceSelection() {
    if (_selectedRow == null || _selectedCol == null) return;
    // Try to advance right first, then down
    int r = _selectedRow!;
    int c = _selectedCol!;

    // Try right
    if (c + 1 < CrosswordLogic.gridSize && _logic.solutionGrid[r][c + 1] != null) {
      _selectedCol = c + 1;
      return;
    }
    // Try down
    if (r + 1 < CrosswordLogic.gridSize && _logic.solutionGrid[r + 1][c] != null) {
      _selectedRow = r + 1;
      return;
    }
    // Find the next empty cell in reading order
    for (int ri = r; ri < CrosswordLogic.gridSize; ri++) {
      for (int ci = 0; ci < CrosswordLogic.gridSize; ci++) {
        if (ri == r && ci <= c) continue;
        if (_logic.solutionGrid[ri][ci] != null && _logic.playerGrid[ri][ci].isEmpty) {
          _selectedRow = ri;
          _selectedCol = ci;
          return;
        }
      }
    }
  }

  void _resetGame() {
    setState(() {
      _logic = CrosswordLogic(difficulty: _difficulty);
      _selectedRow = null;
      _selectedCol = null;
    });
  }

  void _changeDifficulty(GameDifficulty d) {
    setState(() {
      _difficulty = d;
      _logic = CrosswordLogic(difficulty: d);
      _selectedRow = null;
      _selectedCol = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameLayoutWrapper(
      title: 'Crossword Mini',
      onReset: _resetGame,
      difficulty: _difficulty,
      onDifficultyChanged: _changeDifficulty,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildGrid(),
              const SizedBox(height: 20),
              _buildClues(),
              const SizedBox(height: 20),
              _buildKeyboard(),
              const SizedBox(height: 20),
              if (_logic.isGameOver) _buildWinMessage(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGrid() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 350),
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A3C),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white24, width: 2),
          ),
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: CrosswordLogic.gridSize,
            ),
            itemCount: CrosswordLogic.gridSize * CrosswordLogic.gridSize,
            itemBuilder: (context, index) {
              int r = index ~/ CrosswordLogic.gridSize;
              int c = index % CrosswordLogic.gridSize;
              return _buildCell(r, c);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCell(int r, int c) {
    String? solutionChar = _logic.solutionGrid[r][c];
    bool isBlack = solutionChar == null;
    bool isSelected = _selectedRow == r && _selectedCol == c;
    String playerChar = _logic.playerGrid[r][c];
    bool isCorrect = _logic.isCellCorrect(r, c);
    int? clueNumber = _logic.getClueNumberAt(r, c);

    if (isBlack) {
      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A28),
          border: Border.all(color: Colors.white10, width: 0.5),
        ),
      );
    }

    return GestureDetector(
      onTap: () => _onCellTap(r, c),
      child: Container(
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.08),
          border: Border.all(
            color: isSelected ? Theme.of(context).colorScheme.primary : Colors.white24,
            width: isSelected ? 2 : 0.5,
          ),
        ),
        child: Stack(
          children: [
            // Clue number
            if (clueNumber != null)
              Positioned(
                top: 1,
                left: 2,
                child: Text(
                  clueNumber.toString(),
                  style: const TextStyle(fontSize: 8, color: Colors.white38, fontWeight: FontWeight.bold),
                ),
              ),
            // Letter
            Center(
              child: Text(
                playerChar,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: playerChar.isNotEmpty && !isCorrect ? Colors.redAccent : Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClues() {
    List<CrosswordClue> acrossClues = _logic.clues.where((c) => c.isAcross).toList();
    List<CrosswordClue> downClues = _logic.clues.where((c) => !c.isAcross).toList();

    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (acrossClues.isNotEmpty) ...[
            const Text('ACROSS', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
            const SizedBox(height: 6),
            ...acrossClues.map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('${c.number}. ${c.clue}', style: const TextStyle(color: Colors.white70, fontSize: 13)),
            )),
            const SizedBox(height: 10),
          ],
          if (downClues.isNotEmpty) ...[
            const Text('DOWN', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
            const SizedBox(height: 6),
            ...downClues.map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('${c.number}. ${c.clue}', style: const TextStyle(color: Colors.white70, fontSize: 13)),
            )),
          ],
        ],
      ),
    );
  }

  Widget _buildKeyboard() {
    const rows = [
      ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'],
      ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L'],
      ['Z', 'X', 'C', 'V', 'B', 'N', 'M', '⌫'],
    ];

    return Container(
      constraints: const BoxConstraints(maxWidth: 450),
      child: Column(
        children: rows.map((row) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: row.map((key) {
                bool isDelete = key == '⌫';
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: GestureDetector(
                    onTap: () {
                      if (isDelete) {
                        _onDelete();
                      } else {
                        _onLetterInput(key);
                      }
                    },
                    child: Container(
                      width: isDelete ? 48 : 32,
                      height: 38,
                      decoration: BoxDecoration(
                        color: isDelete
                            ? Colors.redAccent.withValues(alpha: 0.3)
                            : Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Center(
                        child: isDelete
                            ? const Icon(Icons.backspace_outlined, size: 16, color: Colors.redAccent)
                            : Text(key, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildWinMessage() {
    return Column(
      children: [
        const Text("🎉 Crossword Complete!",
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
          child: const Text("Next Puzzle"),
        ),
      ],
    );
  }
}
