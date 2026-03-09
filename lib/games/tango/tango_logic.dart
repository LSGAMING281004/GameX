
enum TangoSymbol { empty, sun, moon }

class TangoConnection {
  final int r1, c1, r2, c2;
  final bool isEquals; // true if same, false if opposite (X)
  TangoConnection(this.r1, this.c1, this.r2, this.c2, this.isEquals);
}

class TangoLogic {
  final int size = 6;
  late List<List<TangoSymbol>> grid;
  late List<TangoConnection> connections;
  bool isGameOver = false;

  TangoLogic() {
    initGame();
  }

  void initGame() {
    grid = List.generate(size, (_) => List.generate(size, (_) => TangoSymbol.empty));
    connections = [];
    isGameOver = false;
    _generateLevel();
  }

  void _generateLevel() {
    // Basic level generation: simple connections for now
    connections.add(TangoConnection(0, 0, 0, 1, true)); // 0,0 == 0,1
    connections.add(TangoConnection(2, 2, 2, 3, false)); // 2,2 != 2,3
    connections.add(TangoConnection(4, 4, 5, 4, true)); // 4,4 == 5,4
  }

  void toggleCell(int r, int c) {
    if (isGameOver) {
      return;
    }
    
    // Toggle: empty -> sun -> moon -> empty
    if (grid[r][c] == TangoSymbol.empty) {
      grid[r][c] = TangoSymbol.sun;
    } else if (grid[r][c] == TangoSymbol.sun) {
      grid[r][c] = TangoSymbol.moon;
    } else {
      grid[r][c] = TangoSymbol.empty;
    }
    
    _checkWin();
  }

  void _checkWin() {
    // 1. Grid must be full
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (grid[r][c] == TangoSymbol.empty) {
          return;
        }
      }
    }

    // 2. Balance: Every row/col must have size/2 suns and size/2 moons
    for (int r = 0; r < size; r++) {
      int suns = 0, moons = 0;
      for (int c = 0; c < size; c++) {
        if (grid[r][c] == TangoSymbol.sun) {
          suns++;
        } else {
          moons++;
        }
      }
      if (suns != size ~/ 2 || moons != size ~/ 2) {
        return;
      }
    }
    for (int c = 0; c < size; c++) {
      int suns = 0, moons = 0;
      for (int r = 0; r < size; r++) {
        if (grid[r][c] == TangoSymbol.sun) {
          suns++;
        } else {
          moons++;
        }
      }
      if (suns != size ~/ 2 || moons != size ~/ 2) {
        return;
      }
    }

    // 3. No three in a row/col
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size - 2; c++) {
        if (grid[r][c] == grid[r][c+1] && grid[r][c] == grid[r][c+2]) {
          return;
        }
      }
    }
    for (int c = 0; c < size; c++) {
      for (int r = 0; r < size - 2; r++) {
        if (grid[r][c] == grid[r+1][c] && grid[r][c] == grid[r+2][c]) {
          return;
        }
      }
    }

    // 4. Connections must be satisfied
    for (var conn in connections) {
      TangoSymbol s1 = grid[conn.r1][conn.c1];
      TangoSymbol s2 = grid[conn.r2][conn.c2];
      if (conn.isEquals) {
        if (s1 != s2) {
          return;
        }
      } else {
        if (s1 == s2) {
          return;
        }
      }
    }

    isGameOver = true;
  }
}
