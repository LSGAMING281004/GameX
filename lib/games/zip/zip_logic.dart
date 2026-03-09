import 'dart:math';

class ZipLogic {
  final int size = 5;
  late List<List<int>> grid; // 0 for empty, others are the numbers to connect
  late List<Point<int>> path;
  late List<Point<int>> targetPoints;
  bool isGameOver = false;

  ZipLogic() {
    initGame();
  }

  void initGame() {
    grid = List.generate(size, (_) => List.generate(size, (_) => 0));
    path = [];
    targetPoints = [];
    isGameOver = false;
    _generatePuzzle();
  }

  void _generatePuzzle() {
    // For now, let's create a simple fixed puzzle for Zip
    // Typically, 1 to 4/5 distributed across the grid.
    // Goal: Connect 1 -> 2 -> 3... and cover all cells.
    
    // Simple 5x5 snake path as a base
    List<Point<int>> fullPath = [];
    for (int r = 0; r < size; r++) {
      if (r % 2 == 0) {
        for (int c = 0; c < size; c++) {
          fullPath.add(Point(r, c));
        }
      } else {
        for (int c = size - 1; c >= 0; c--) {
          fullPath.add(Point(r, c));
        }
      }
    }

    // Place numbers at start, middle, end
    grid[fullPath[0].x][fullPath[0].y] = 1;
    targetPoints.add(fullPath[0]);
    
    grid[fullPath[12].x][fullPath[12].y] = 2;
    targetPoints.add(fullPath[12]);
    
    grid[fullPath[24].x][fullPath[24].y] = 3;
    targetPoints.add(fullPath[24]);

    // Start player at 1
    path.add(fullPath[0]);
  }

  bool addCell(int r, int c) {
    if (isGameOver) {
      return false;
    }
    
    Point<int> p = Point(r, c);
    
    // If tapping the last point, remove it (undo)
    if (path.isNotEmpty && path.last == p) {
      if (path.length > 1) {
        path.removeLast();
        return true;
      }
      return false;
    }

    // Check if cell is adjacent to the last path point
    if (path.isNotEmpty) {
      Point<int> last = path.last;
      int dist = (last.x - r).abs() + (last.y - c).abs();
      if (dist != 1) {
        return false;
      }
      
      // Cell must not already be in path
      if (path.contains(p)) {
        return false;
      }
      
      // If cell has a number, it must be the NEXT consecutive target point
      int cellValue = grid[r][c];
      if (cellValue > 0) {
        int currentNumberReached = 0;
        for (var point in path) {
          if (grid[point.x][point.y] > 0) {
            currentNumberReached = grid[point.x][point.y];
          }
        }
        
        if (cellValue != currentNumberReached + 1) {
          return false;
        }
      }
      
      path.add(p);
      _checkWin();
      return true;
    }
    return false;
  }

  void _checkWin() {
    // Check if all path cells are filled (snake length == size*size)
    // and all target points are reached in order
    if (path.length == size * size) {
      int lastTarget = grid[targetPoints.last.x][targetPoints.last.y];
      int currentVal = 0;
      for (var p in path) {
        if (grid[p.x][p.y] > 0) {
          if (grid[p.x][p.y] != currentVal + 1) {
            return;
          }
          currentVal = grid[p.x][p.y];
        }
      }
      if (currentVal == lastTarget) {
        isGameOver = true;
      }
    }
  }

  void reset() {
    initGame();
  }
}
