import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import '../../core/models/game_meta.dart';
import 'mini_sudoku_logic.dart';

class MiniSudokuScreen extends StatefulWidget {
  final GameDifficulty difficulty;
  const MiniSudokuScreen({super.key, this.difficulty = GameDifficulty.medium});

  @override
  State<MiniSudokuScreen> createState() => _MiniSudokuScreenState();
}

class _MiniSudokuScreenState extends State<MiniSudokuScreen> {
  late MiniSudokuLogic _logic;
  late GameDifficulty _difficulty;
  int? _selectedRow;
  int? _selectedCol;
  bool _isNoteMode = false;

  @override
  void initState() {
    super.initState();
    _difficulty = widget.difficulty;
    _logic = MiniSudokuLogic(difficulty: _difficulty);
  }

  void _onCellTap(int r, int c) {
    setState(() {
      _selectedRow = r;
      _selectedCol = c;
    });
  }

  void _onNumberInput(int val) {
    if (_selectedRow == null || _selectedCol == null) return;
    
    setState(() {
      if (_isNoteMode) {
        _logic.toggleNote(_selectedRow!, _selectedCol!, val);
      } else {
        _logic.setCell(_selectedRow!, _selectedCol!, val);
      }
    });
  }

  void _toggleNoteMode() {
    setState(() {
      _isNoteMode = !_isNoteMode;
    });
  }

  void _resetGame() {
    setState(() {
      _logic = MiniSudokuLogic(difficulty: _difficulty);
      _selectedRow = null;
      _selectedCol = null;
    });
  }

  void _changeDifficulty(GameDifficulty d) {
    setState(() {
      _difficulty = d;
      _logic = MiniSudokuLogic(difficulty: d);
      _selectedRow = null;
      _selectedCol = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameLayoutWrapper(
      title: 'Mini Sudoku',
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
              const SizedBox(height: 30),
              _buildNumberPad(),
              const SizedBox(height: 20),
              _buildControls(),
              if (_logic.isGameOver) _buildWinMessage(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGrid() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24, width: 2),
      ),
      child: Column(
        children: List.generate(MiniSudokuLogic.rows, (r) {
          return Row(
            children: List.generate(MiniSudokuLogic.cols, (c) {
              return Expanded(child: _buildCell(r, c));
            }),
          );
        }),
      ),
    );
  }

  Widget _buildCell(int r, int c) {
    bool isSelected = _selectedRow == r && _selectedCol == c;
    bool isInitial = _logic.initialCells[r][c];
    int val = _logic.grid[r][c];
    Set<int> cellNotes = _logic.notes[r][c];

    // Determine borders for 2x3 blocks
    BorderSide thick = const BorderSide(color: Colors.white54, width: 2);
    BorderSide thin = const BorderSide(color: Colors.white10, width: 1);

    return AspectRatio(
      aspectRatio: 1,
      child: GestureDetector(
        onTap: () => _onCellTap(r, c),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isSelected 
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.3) 
                : (isInitial ? Colors.white.withValues(alpha: 0.05) : Colors.transparent),
            border: Border(
              right: (c == 2 || c == 5) ? thick : thin,
              bottom: (r == 1 || r == 3 || r == 5) ? thick : thin,
            ),
          ),
          child: Center(
            child: val != 0 
                ? Text(
                    val.toString(),
                    style: TextStyle(
                      fontSize: 24, 
                      fontWeight: isInitial ? FontWeight.bold : FontWeight.normal,
                      color: isInitial ? Colors.white : Colors.blueAccent,
                    ),
                  )
                : _buildNotes(cellNotes),
          ),
        ),
      ),
    );
  }

  Widget _buildNotes(Set<int> notes) {
    if (notes.isEmpty) return const SizedBox.shrink();
    return GridView.count(
      crossAxisCount: 3,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(2),
      children: List.generate(6, (index) {
        int n = index + 1;
        return Center(
          child: Text(
            notes.contains(n) ? n.toString() : "",
            style: const TextStyle(fontSize: 8, color: Colors.white38),
          ),
        );
      }),
    );
  }

  Widget _buildNumberPad() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: List.generate(6, (index) {
        int val = index + 1;
        return GestureDetector(
          onTap: () => _onNumberInput(val),
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white10),
            ),
            child: Center(
              child: Text(val.toString(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ElevatedButton.icon(
          onPressed: _toggleNoteMode,
          icon: Icon(_isNoteMode ? Icons.edit : Icons.edit_outlined),
          label: Text(_isNoteMode ? "NOTES ON" : "NOTES OFF"),
          style: ElevatedButton.styleFrom(
            backgroundColor: _isNoteMode ? Colors.orangeAccent : Theme.of(context).cardTheme.color,
            foregroundColor: Colors.white,
          ),
        ),
        const SizedBox(width: 12),
        IconButton(
          onPressed: () => _onNumberInput(0), // Eraser
          icon: const Icon(Icons.backspace_outlined),
          style: IconButton.styleFrom(
            backgroundColor: Theme.of(context).cardTheme.color,
          ),
        ),
      ],
    );
  }

  Widget _buildWinMessage() {
    return Padding(
      padding: const EdgeInsets.only(top: 20.0),
      child: Column(
        children: [
          const Text(
            "Correct! Logic Mastery! 🎉",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.greenAccent),
          ),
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
      ),
    );
  }
}
