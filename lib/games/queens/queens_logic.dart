
class QueensLogic {
  final int size = 8;
  late List<List<int>> grid; // 0: empty, 1: Queen, 2: X
  late List<List<int>> regions; // Region ID for each cell
  bool isGameOver = false;

  QueensLogic() {
    initGame();
  }

  void initGame() {
    grid = List.generate(size, (_) => List.generate(size, (_) => 0));
    regions = List.generate(size, (_) => List.generate(size, (_) => 0));
    isGameOver = false;
    _generateLevel();
  }

  void _generateLevel() {
    // Basic level generation: simple rectangular regions for now
    // In a real version, these would be irregular shapes.
    // For 8x8, let's create 8 regions.
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        regions[r][c] = r; // Each row is a region (very simple)
      }
    }
  }

  void toggleCell(int r, int c) {
    if (isGameOver) {
      return;
    }
    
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
    List<int> queenCols = [];
    List<int> queenRegions = [];

    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (grid[r][c] == 1) {
          queenCount++;
          // Adjacency check (including diagonals)
          if (!_isQueenPositionValid(r, c)) {
            return;
          }
          
          if (queenRows.contains(r)) {
            return;
          }
          if (queenCols.contains(c)) {
            return;
          }
          if (queenRegions.contains(regions[r][c])) {
            return;
          }
          
          queenRows.add(r);
          queenCols.add(c);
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
        if (dr == 0 && dc == 0) {
          continue;
        }
        int nr = r + dr;
        int nc = c + dc;
        if (nr >= 0 && nr < size && nc >= 0 && nc < size) {
          if (grid[nr][nc] == 1) {
            return false;
          }
        }
      }
    }
    return true;
  }
}
