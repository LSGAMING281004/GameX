import 'dart:math';

class LightsOutLogic {
  static const int gridSize = 5;
  late List<List<bool>> grid;
  int moves = 0;
  bool isSolved = false;

  LightsOutLogic() {
    initGame();
  }

  void initGame() {
    grid = List.generate(gridSize, (_) => List.generate(gridSize, (_) => false));
    moves = 0;
    isSolved = false;
    _shuffle();
  }

  void _shuffle() {
    final random = Random();
    int shuffleMoves = 20; // Number of random clicks to create a solvable puzzle
    
    while (shuffleMoves > 0) {
      int r = random.nextInt(gridSize);
      int c = random.nextInt(gridSize);
      toggle(r, c, recordMove: false);
      shuffleMoves--;
    }
    
    // Ensure it's not solved immediately
    if (_checkWin()) {
      _shuffle();
    }
  }

  void toggle(int row, int col, {bool recordMove = true}) {
    if (isSolved && recordMove) return;

    _toggleCell(row, col);
    _toggleCell(row - 1, col); // Top
    _toggleCell(row + 1, col); // Bottom
    _toggleCell(row, col - 1); // Left
    _toggleCell(row, col + 1); // Right

    if (recordMove) {
      moves++;
      isSolved = _checkWin();
    }
  }

  void _toggleCell(int r, int c) {
    if (r >= 0 && r < gridSize && c >= 0 && c < gridSize) {
      grid[r][c] = !grid[r][c];
    }
  }

  bool _checkWin() {
    for (var row in grid) {
      for (var cell in row) {
        if (cell) return false; // If any light is ON (true), not solved
      }
    }
    return true;
  }
}
