import 'dart:math';
import '../../core/models/game_meta.dart';

class MinesweeperLogic {
  late int rows;
  late int cols;
  late int mineCount;
  late List<List<bool>> mines;
  late List<List<bool>> revealed;
  late List<List<bool>> flagged;
  late List<List<int>> adjacentCounts; // -1 for mine, 0-8 for adjacent count
  bool isGameOver = false;
  bool isWin = false;
  bool firstClick = true;
  int revealedCount = 0;
  GameDifficulty difficulty;

  MinesweeperLogic({this.difficulty = GameDifficulty.medium}) {
    initGame();
  }

  void _configFromDifficulty() {
    switch (difficulty) {
      case GameDifficulty.easy:
        rows = 8;
        cols = 8;
        mineCount = 10;
      case GameDifficulty.medium:
        rows = 10;
        cols = 10;
        mineCount = 20;
      case GameDifficulty.hard:
        rows = 12;
        cols = 12;
        mineCount = 35;
    }
  }

  void initGame() {
    _configFromDifficulty();
    mines = List.generate(rows, (_) => List.generate(cols, (_) => false));
    revealed = List.generate(rows, (_) => List.generate(cols, (_) => false));
    flagged = List.generate(rows, (_) => List.generate(cols, (_) => false));
    adjacentCounts = List.generate(rows, (_) => List.generate(cols, (_) => 0));
    isGameOver = false;
    isWin = false;
    firstClick = true;
    revealedCount = 0;
  }

  void _placeMines(int safeR, int safeC) {
    final random = Random();
    int placed = 0;

    // Determine safe zone around first click
    Set<String> safeZone = {};
    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        safeZone.add('${safeR + dr},${safeC + dc}');
      }
    }

    while (placed < mineCount) {
      int r = random.nextInt(rows);
      int c = random.nextInt(cols);
      if (!mines[r][c] && !safeZone.contains('$r,$c')) {
        mines[r][c] = true;
        placed++;
      }
    }

    // Calculate adjacent counts
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (mines[r][c]) {
          adjacentCounts[r][c] = -1;
        } else {
          int count = 0;
          for (int dr = -1; dr <= 1; dr++) {
            for (int dc = -1; dc <= 1; dc++) {
              if (dr == 0 && dc == 0) continue;
              int nr = r + dr, nc = c + dc;
              if (nr >= 0 && nr < rows && nc >= 0 && nc < cols && mines[nr][nc]) {
                count++;
              }
            }
          }
          adjacentCounts[r][c] = count;
        }
      }
    }
  }

  void reveal(int r, int c) {
    if (isGameOver || isWin || revealed[r][c] || flagged[r][c]) return;

    if (firstClick) {
      firstClick = false;
      _placeMines(r, c);
    }

    if (mines[r][c]) {
      // Hit a mine!
      isGameOver = true;
      _revealAllMines();
      return;
    }

    // Flood fill reveal
    _floodReveal(r, c);

    // Check win
    if (revealedCount == rows * cols - mineCount) {
      isWin = true;
    }
  }

  void _floodReveal(int r, int c) {
    if (r < 0 || r >= rows || c < 0 || c >= cols) return;
    if (revealed[r][c] || flagged[r][c] || mines[r][c]) return;

    revealed[r][c] = true;
    revealedCount++;

    // If cell has no adjacent mines, reveal neighbors
    if (adjacentCounts[r][c] == 0) {
      for (int dr = -1; dr <= 1; dr++) {
        for (int dc = -1; dc <= 1; dc++) {
          if (dr == 0 && dc == 0) continue;
          _floodReveal(r + dr, c + dc);
        }
      }
    }
  }

  void toggleFlag(int r, int c) {
    if (isGameOver || isWin || revealed[r][c]) return;
    flagged[r][c] = !flagged[r][c];
  }

  void _revealAllMines() {
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (mines[r][c]) {
          revealed[r][c] = true;
        }
      }
    }
  }

  int get flagCount {
    int count = 0;
    for (var row in flagged) {
      for (var cell in row) {
        if (cell) count++;
      }
    }
    return count;
  }

  int get remainingMines => mineCount - flagCount;
}
