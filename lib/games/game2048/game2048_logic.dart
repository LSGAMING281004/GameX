import 'dart:math';

class Game2048Logic {
  static const int size = 4;
  late List<List<int>> grid;
  int score = 0;
  bool isGameOver = false;

  Game2048Logic() {
    initGame();
  }

  void initGame() {
    grid = List.generate(size, (_) => List.generate(size, (_) => 0));
    score = 0;
    isGameOver = false;
    _addRandomTile();
    _addRandomTile();
  }

  void _addRandomTile() {
    List<Point<int>> emptyCells = [];
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (grid[r][c] == 0) {
          emptyCells.add(Point(r, c));
        }
      }
    }

    if (emptyCells.isNotEmpty) {
      final cell = emptyCells[Random().nextInt(emptyCells.length)];
      grid[cell.x][cell.y] = Random().nextDouble() < 0.9 ? 2 : 4;
    }
  }

  bool move(Direction dir) {
    if (isGameOver) {
      return false;
    }

    bool moved = false;

    if (dir == Direction.left || dir == Direction.right) {
      for (int r = 0; r < size; r++) {
        List<int> row = List.from(grid[r]);
        if (dir == Direction.right) {
          row = row.reversed.toList();
        }
        
        List<int> processed = _processList(row);
        
        if (dir == Direction.right) {
          processed = processed.reversed.toList();
        }
        
        for (int c = 0; c < size; c++) {
          if (grid[r][c] != processed[c]) {
            moved = true;
          }
          grid[r][c] = processed[c];
        }
      }
    } else {
      for (int c = 0; c < size; c++) {
        List<int> col = [];
        for (int r = 0; r < size; r++) {
          col.add(grid[r][c]);
        }
        if (dir == Direction.down) {
          col = col.reversed.toList();
        }
        
        List<int> processed = _processList(col);
        
        if (dir == Direction.down) {
          processed = processed.reversed.toList();
        }
        
        for (int r = 0; r < size; r++) {
          if (grid[r][c] != processed[r]) {
            moved = true;
          }
          grid[r][c] = processed[r];
        }
      }
    }

    if (moved) {
      _addRandomTile();
      if (_checkGameOver()) {
        isGameOver = true;
      }
    }

    return moved;
  }

  List<int> _processList(List<int> list) {
    // 1. Remove zeros
    List<int> filtered = list.where((x) => x != 0).toList();
    
    // 2. Merge
    List<int> merged = [];
    for (int i = 0; i < filtered.length; i++) {
      if (i < filtered.length - 1 && filtered[i] == filtered[i + 1]) {
        int newValue = filtered[i] * 2;
        merged.add(newValue);
        score += newValue;
        i++;
      } else {
        merged.add(filtered[i]);
      }
    }
    
    // 3. Pad with zeros
    while (merged.length < size) {
      merged.add(0);
    }
    
    return merged;
  }

  bool _checkGameOver() {
    // Check for empty cells
    for (var row in grid) {
      if (row.contains(0)) {
        return false;
      }
    }
    // Check for possible merges
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (r < size - 1 && grid[r][c] == grid[r + 1][c]) {
          return false;
        }
        if (c < size - 1 && grid[r][c] == grid[r][c + 1]) {
          return false;
        }
      }
    }
    return true;
  }
}

enum Direction { up, down, left, right }
