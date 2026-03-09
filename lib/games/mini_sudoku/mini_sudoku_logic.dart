import 'dart:math';

class MiniSudokuLogic {
  static const int rows = 6;
  static const int cols = 6;
  static const int boxRows = 2;
  static const int boxCols = 3;

  late List<List<int>> grid; // Current state
  late List<List<int>> solvedGrid; // Canonical solution
  late List<List<bool>> initialCells; // Cells that were provided initially
  late List<List<Set<int>>> notes; // User notes
  
  bool isGameOver = false;

  MiniSudokuLogic() {
    initGame();
  }

  void initGame() {
    grid = List.generate(rows, (_) => List.generate(cols, (_) => 0));
    solvedGrid = List.generate(rows, (_) => List.generate(cols, (_) => 0));
    initialCells = List.generate(rows, (_) => List.generate(cols, (_) => false));
    notes = List.generate(rows, (_) => List.generate(cols, (_) => {}));
    isGameOver = false;
    _generatePuzzle();
  }

  void _generatePuzzle() {
    // 1. Generate full solved grid
    _fillGrid(solvedGrid);
    
    // 2. Remove cells to create puzzle
    // Copy solved to grid
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        grid[r][c] = solvedGrid[r][c];
      }
    }

    // Remove ~20 cells
    final random = Random();
    int removed = 0;
    while (removed < 18) {
      int r = random.nextInt(rows);
      int c = random.nextInt(cols);
      if (grid[r][c] != 0) {
        grid[r][c] = 0;
        removed++;
      }
    }

    // Mark initial cells
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (grid[r][c] != 0) initialCells[r][c] = true;
      }
    }
  }

  bool _fillGrid(List<List<int>> g) {
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (g[r][c] == 0) {
          List<int> numbers = [1, 2, 3, 4, 5, 6]..shuffle();
          for (int num in numbers) {
            if (_isValid(g, r, c, num)) {
              g[r][c] = num;
              if (_fillGrid(g)) {
                return true;
              }
              g[r][c] = 0;
            }
          }
          return false;
        }
      }
    }
    return true;
  }

  bool _isValid(List<List<int>> g, int r, int c, int num) {
    // Row
    for (int i = 0; i < cols; i++) {
      if (g[r][i] == num) {
        return false;
      }
    }
    // Col
    for (int i = 0; i < rows; i++) {
      if (g[i][c] == num) {
        return false;
      }
    }
    // Box (2x3)
    int startRow = (r ~/ boxRows) * boxRows;
    int startCol = (c ~/ boxCols) * boxCols;
    for (int i = 0; i < boxRows; i++) {
      for (int j = 0; j < boxCols; j++) {
        if (g[startRow + i][startCol + j] == num) {
          return false;
        }
      }
    }
    return true;
  }

  bool setCell(int r, int c, int val) {
    if (initialCells[r][c] || isGameOver) {
      return false;
    }
    grid[r][c] = val;
    _checkWin();
    return true;
  }

  void toggleNote(int r, int c, int val) {
    if (grid[r][c] != 0 || initialCells[r][c]) {
      return;
    }
    if (notes[r][c].contains(val)) {
      notes[r][c].remove(val);
    } else {
      notes[r][c].add(val);
    }
  }

  void _checkWin() {
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (grid[r][c] == 0 || grid[r][c] != solvedGrid[r][c]) {
          return;
        }
      }
    }
    isGameOver = true;
  }
}
