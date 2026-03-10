import 'dart:math';
import '../../core/models/game_meta.dart';

enum TangoSymbol { empty, sun, moon }

class TangoConnection {
  final int r1, c1, r2, c2;
  final bool isEquals; // true if same, false if opposite (X)
  TangoConnection(this.r1, this.c1, this.r2, this.c2, this.isEquals);
}

class TangoLogic {
  late int size;
  late List<List<TangoSymbol>> grid;
  late List<List<TangoSymbol>> solution;
  late List<List<bool>> prefilled;
  late List<TangoConnection> connections;
  bool isGameOver = false;
  GameDifficulty difficulty;

  TangoLogic({this.difficulty = GameDifficulty.medium}) {
    initGame();
  }

  int _sizeForDifficulty() {
    switch (difficulty) {
      case GameDifficulty.easy:
        return 4;
      case GameDifficulty.medium:
        return 6;
      case GameDifficulty.hard:
        return 8;
    }
  }

  int _connectionCount() {
    switch (difficulty) {
      case GameDifficulty.easy:
        return 4;
      case GameDifficulty.medium:
        return 7;
      case GameDifficulty.hard:
        return 10;
    }
  }

  int _hintCount() {
    switch (difficulty) {
      case GameDifficulty.easy:
        return (size * size * 0.35).round();
      case GameDifficulty.medium:
        return (size * size * 0.15).round();
      case GameDifficulty.hard:
        return (size * size * 0.05).round();
    }
  }

  void initGame() {
    size = _sizeForDifficulty();
    grid = List.generate(size, (_) => List.generate(size, (_) => TangoSymbol.empty));
    solution = List.generate(size, (_) => List.generate(size, (_) => TangoSymbol.empty));
    prefilled = List.generate(size, (_) => List.generate(size, (_) => false));
    connections = [];
    isGameOver = false;
    _generatePuzzle();
  }

  void _generatePuzzle() {
    // Step 1: Generate a valid solved grid using backtracking
    _generateSolution(0, 0);

    // Step 2: Generate connections from the solution
    _generateConnections();

    // Step 3: Pre-fill some cells as hints
    _addHints();
  }

  bool _generateSolution(int r, int c) {
    if (r == size) return true;
    int nextR = c + 1 < size ? r : r + 1;
    int nextC = c + 1 < size ? c + 1 : 0;

    List<TangoSymbol> symbols = [TangoSymbol.sun, TangoSymbol.moon];
    symbols.shuffle(Random());

    for (var sym in symbols) {
      solution[r][c] = sym;
      if (_isValidPartial(r, c)) {
        if (_generateSolution(nextR, nextC)) {
          return true;
        }
      }
      solution[r][c] = TangoSymbol.empty;
    }
    return false;
  }

  bool _isValidPartial(int r, int c) {
    TangoSymbol sym = solution[r][c];
    int half = size ~/ 2;

    // Row balance check
    int sunR = 0, moonR = 0;
    for (int i = 0; i < size; i++) {
      if (solution[r][i] == TangoSymbol.sun) sunR++;
      if (solution[r][i] == TangoSymbol.moon) moonR++;
    }
    if (sunR > half || moonR > half) return false;

    // Col balance check
    int sunC = 0, moonC = 0;
    for (int i = 0; i < size; i++) {
      if (solution[i][c] == TangoSymbol.sun) sunC++;
      if (solution[i][c] == TangoSymbol.moon) moonC++;
    }
    if (sunC > half || moonC > half) return false;

    // No 3 in a row horizontally
    if (c >= 2 &&
        solution[r][c - 1] == sym &&
        solution[r][c - 2] == sym) {
      return false;
    }

    // No 3 in a row vertically
    if (r >= 2 &&
        solution[r - 1][c] == sym &&
        solution[r - 2][c] == sym) {
      return false;
    }

    return true;
  }

  void _generateConnections() {
    connections = [];
    final random = Random();
    int targetCount = _connectionCount();

    // Collect all valid adjacent pairs
    List<List<int>> horizontalPairs = [];
    List<List<int>> verticalPairs = [];

    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size - 1; c++) {
        horizontalPairs.add([r, c, r, c + 1]);
      }
    }
    for (int r = 0; r < size - 1; r++) {
      for (int c = 0; c < size; c++) {
        verticalPairs.add([r, c, r + 1, c]);
      }
    }

    List<List<int>> allPairs = [...horizontalPairs, ...verticalPairs];
    allPairs.shuffle(random);

    // Track which cells already have connections to avoid overloading
    Set<String> usedCells = {};

    for (var pair in allPairs) {
      if (connections.length >= targetCount) break;

      String key1 = '${pair[0]},${pair[1]}';
      String key2 = '${pair[2]},${pair[3]}';

      // Each cell can participate in at most one connection
      if (usedCells.contains(key1) || usedCells.contains(key2)) continue;

      TangoSymbol s1 = solution[pair[0]][pair[1]];
      TangoSymbol s2 = solution[pair[2]][pair[3]];
      bool isEquals = (s1 == s2);

      connections.add(TangoConnection(pair[0], pair[1], pair[2], pair[3], isEquals));
      usedCells.add(key1);
      usedCells.add(key2);
    }
  }

  void _addHints() {
    final random = Random();
    int hintCount = _hintCount();
    List<List<int>> allCells = [];

    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        allCells.add([r, c]);
      }
    }
    allCells.shuffle(random);

    for (int i = 0; i < hintCount && i < allCells.length; i++) {
      int r = allCells[i][0];
      int c = allCells[i][1];
      grid[r][c] = solution[r][c];
      prefilled[r][c] = true;
    }
  }

  void toggleCell(int r, int c) {
    if (isGameOver || prefilled[r][c]) return;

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
        if (grid[r][c] == TangoSymbol.empty) return;
      }
    }

    // 2. Balance: Every row/col must have size/2 suns and size/2 moons
    int half = size ~/ 2;
    for (int r = 0; r < size; r++) {
      int suns = 0, moons = 0;
      for (int c = 0; c < size; c++) {
        if (grid[r][c] == TangoSymbol.sun) {
          suns++;
        } else {
          moons++;
        }
      }
      if (suns != half || moons != half) return;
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
      if (suns != half || moons != half) return;
    }

    // 3. No three in a row/col
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size - 2; c++) {
        if (grid[r][c] == grid[r][c + 1] && grid[r][c] == grid[r][c + 2]) return;
      }
    }
    for (int c = 0; c < size; c++) {
      for (int r = 0; r < size - 2; r++) {
        if (grid[r][c] == grid[r + 1][c] && grid[r][c] == grid[r + 2][c]) return;
      }
    }

    // 4. Connections must be satisfied
    for (var conn in connections) {
      TangoSymbol s1 = grid[conn.r1][conn.c1];
      TangoSymbol s2 = grid[conn.r2][conn.c2];
      if (conn.isEquals) {
        if (s1 != s2) return;
      } else {
        if (s1 == s2) return;
      }
    }

    isGameOver = true;
  }
}
