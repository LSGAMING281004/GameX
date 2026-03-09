import 'dart:math';

class Puzzle15Logic {
  static const int gridSize = 4;
  late List<int> tiles;
  int emptyIndex = 15;
  int moves = 0;
  bool isSolved = false;

  Puzzle15Logic() {
    initGame();
  }

  void initGame() {
    tiles = List.generate(16, (index) => index + 1);
    tiles[15] = 0; // 0 represents the empty slot
    emptyIndex = 15;
    moves = 0;
    isSolved = false;
    _shuffle();
  }

  void _shuffle() {
    final random = Random();
    int shuffleMoves = 100;
    
    while (shuffleMoves > 0) {
      List<int> validMoves = _getValidAdjacentIndices(emptyIndex);
      int moveToIndex = validMoves[random.nextInt(validMoves.length)];
      _swap(emptyIndex, moveToIndex);
      emptyIndex = moveToIndex;
      shuffleMoves--;
    }
    
    // Reset moves after shuffle
    moves = 0;
    
    // Ensure it's not solved immediately after shuffle (unlikely but possible)
    if (_checkWin()) {
      _shuffle();
    }
  }

  List<int> _getValidAdjacentIndices(int index) {
    List<int> adjacent = [];
    int row = index ~/ gridSize;
    int col = index % gridSize;

    if (row > 0) adjacent.add(index - gridSize); // Top
    if (row < gridSize - 1) adjacent.add(index + gridSize); // Bottom
    if (col > 0) adjacent.add(index - 1); // Left
    if (col < gridSize - 1) adjacent.add(index + 1); // Right

    return adjacent;
  }

  bool moveTile(int index) {
    if (isSolved) return false;

    List<int> validMoves = _getValidAdjacentIndices(index);
    if (validMoves.contains(emptyIndex)) {
      _swap(index, emptyIndex);
      emptyIndex = index;
      moves++;
      isSolved = _checkWin();
      return true;
    }
    return false;
  }

  void _swap(int i, int j) {
    int temp = tiles[i];
    tiles[i] = tiles[j];
    tiles[j] = temp;
  }

  bool _checkWin() {
    for (int i = 0; i < 15; i++) {
      if (tiles[i] != i + 1) return false;
    }
    return tiles[15] == 0;
  }
}
