import 'dart:math';
import '../../core/models/game_meta.dart';

class QueensLogic {
  late int size;
  late List<List<int>> grid; // 0: empty, 1: Queen, 2: X
  late List<List<int>> regions; // Region ID for each cell
  bool isGameOver = false;
  GameDifficulty difficulty;

  QueensLogic({this.difficulty = GameDifficulty.medium}) {
    initGame();
  }

  int _sizeForDifficulty() {
    switch (difficulty) {
      case GameDifficulty.easy:
        return 5;
      case GameDifficulty.medium:
        return 7;
      case GameDifficulty.hard:
        return 9;
    }
  }

  void initGame() {
    size = _sizeForDifficulty();
    grid = List.generate(size, (_) => List.generate(size, (_) => 0));
    regions = List.generate(size, (_) => List.generate(size, (_) => -1));
    isGameOver = false;
    _generateLevel();
  }

  void _generateLevel() {
    // Step 1: Find a valid queen placement using backtracking
    List<int> queenCols = List.filled(size, -1);
    _placeQueens(queenCols, 0);

    // Step 2: Build irregular regions around each queen
    _buildRegions(queenCols);
  }

  bool _placeQueens(List<int> queenCols, int row) {
    if (row == size) return true;

    List<int> cols = List.generate(size, (i) => i)..shuffle(Random());

    for (int c in cols) {
      if (_isQueenSafe(queenCols, row, c)) {
        queenCols[row] = c;
        if (_placeQueens(queenCols, row + 1)) {
          return true;
        }
        queenCols[row] = -1;
      }
    }
    return false;
  }

  bool _isQueenSafe(List<int> queenCols, int row, int col) {
    for (int r = 0; r < row; r++) {
      int c = queenCols[r];
      if (c == col) return false; // Same column
      if ((r - row).abs() == (c - col).abs()) return false; // Diagonal
      // Adjacent check (including diagonal adjacency)
      if ((r - row).abs() <= 1 && (c - col).abs() <= 1) return false;
    }
    return true;
  }

  void _buildRegions(List<int> queenCols) {
    final random = Random();

    // Initialize: each queen starts owning its own cell
    for (int r = 0; r < size; r++) {
      regions[r][queenCols[r]] = r;
    }

    // Grow regions using BFS to fill the entire grid
    // Each region expands from its queen cell outward
    List<List<List<int>>> frontier = List.generate(size, (_) => []);
    for (int r = 0; r < size; r++) {
      frontier[r].add([r, queenCols[r]]);
    }

    bool hasUnassigned = true;
    int maxIter = size * size * 10;
    int iter = 0;

    while (hasUnassigned && iter < maxIter) {
      iter++;
      hasUnassigned = false;

      // Shuffle region order for randomness
      List<int> regionOrder = List.generate(size, (i) => i)..shuffle(random);

      for (int regionId in regionOrder) {
        if (frontier[regionId].isEmpty) continue;

        // Pick a random frontier cell
        int fIdx = random.nextInt(frontier[regionId].length);
        var cell = frontier[regionId][fIdx];
        int cr = cell[0], cc = cell[1];

        // Get unassigned neighbors
        List<List<int>> neighbors = [];
        for (var d in [[-1, 0], [1, 0], [0, -1], [0, 1]]) {
          int nr = cr + d[0], nc = cc + d[1];
          if (nr >= 0 && nr < size && nc >= 0 && nc < size && regions[nr][nc] == -1) {
            neighbors.add([nr, nc]);
          }
        }

        if (neighbors.isNotEmpty) {
          var chosen = neighbors[random.nextInt(neighbors.length)];
          regions[chosen[0]][chosen[1]] = regionId;
          frontier[regionId].add(chosen);
        } else {
          // Remove exhausted frontier cell
          frontier[regionId].removeAt(fIdx);
        }
      }

      // Check if all cells are assigned
      hasUnassigned = false;
      for (int r = 0; r < size; r++) {
        for (int c = 0; c < size; c++) {
          if (regions[r][c] == -1) {
            hasUnassigned = true;
            break;
          }
        }
        if (hasUnassigned) break;
      }
    }

    // Safety: assign any remaining -1 cells to nearest region
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (regions[r][c] == -1) {
          // Find closest assigned neighbor
          for (var d in [[-1, 0], [1, 0], [0, -1], [0, 1]]) {
            int nr = r + d[0], nc = c + d[1];
            if (nr >= 0 && nr < size && nc >= 0 && nc < size && regions[nr][nc] != -1) {
              regions[r][c] = regions[nr][nc];
              break;
            }
          }
        }
      }
    }
  }

  void toggleCell(int r, int c) {
    if (isGameOver) return;

    // Toggle sequence: 0 -> 2 (X) -> 1 (Queen) -> 0
    if (grid[r][c] == 0) {
      grid[r][c] = 2; // X
    } else if (grid[r][c] == 2) {
      grid[r][c] = 1; // Queen
    } else {
      grid[r][c] = 0; // Empty
    }

    _checkWin();
  }

  void _checkWin() {
    int queenCount = 0;
    List<int> queenRows = [];
    List<int> queenColsList = [];
    List<int> queenRegions = [];

    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (grid[r][c] == 1) {
          queenCount++;
          // Adjacency check (including diagonals)
          if (!_isQueenPositionValid(r, c)) return;

          if (queenRows.contains(r)) return;
          if (queenColsList.contains(c)) return;
          if (queenRegions.contains(regions[r][c])) return;

          queenRows.add(r);
          queenColsList.add(c);
          queenRegions.add(regions[r][c]);
        }
      }
    }

    if (queenCount == size) {
      isGameOver = true;
    }
  }

  bool _isQueenPositionValid(int r, int c) {
    // Check 8 surrounding cells for another queen
    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) continue;
        int nr = r + dr;
        int nc = c + dc;
        if (nr >= 0 && nr < size && nc >= 0 && nc < size) {
          if (grid[nr][nc] == 1) return false;
        }
      }
    }
    return true;
  }
}
