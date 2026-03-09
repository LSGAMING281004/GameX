import 'dart:math';

class AvoidBombLogic {
  static const int gridSize = 6;
  static const int bombCount = 6;
  
  late List<List<bool>> bombGrid;
  late List<List<bool>> revealedGrid;
  bool isGameOver = false;
  bool isWin = false;
  int safeCellsRevealed = 0;

  AvoidBombLogic() {
    initGame();
  }

  void initGame() {
    bombGrid = List.generate(gridSize, (_) => List.generate(gridSize, (_) => false));
    revealedGrid = List.generate(gridSize, (_) => List.generate(gridSize, (_) => false));
    isGameOver = false;
    isWin = false;
    safeCellsRevealed = 0;
    _placeBombs();
  }

  void _placeBombs() {
    final random = Random();
    int bombsPlaced = 0;
    while (bombsPlaced < bombCount) {
      int r = random.nextInt(gridSize);
      int c = random.nextInt(gridSize);
      if (!bombGrid[r][c]) {
        bombGrid[r][c] = true;
        bombsPlaced++;
      }
    }
  }

  void reveal(int r, int c) {
    if (isGameOver || isWin || revealedGrid[r][c]) return;

    if (bombGrid[r][c]) {
      isGameOver = true;
      _revealAll();
    } else {
      revealedGrid[r][c] = true;
      safeCellsRevealed++;
      if (safeCellsRevealed == (gridSize * gridSize) - bombCount) {
        isWin = true;
        _revealAll();
      }
    }
  }

  void _revealAll() {
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        revealedGrid[r][c] = true;
      }
    }
  }
}
