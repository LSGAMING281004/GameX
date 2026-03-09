import 'dart:math';

class DotsAndBoxesLogic {
  static const int rows = 5;
  static const int cols = 5;

  late List<List<bool>> horizontalEdges;
  late List<List<bool>> verticalEdges;
  late List<List<int?>> boxes; // 1 for Player 1, 2 for Player 2 (Bot)
  
  bool isPlayer1Turn = true;
  int player1Score = 0;
  int player2Score = 0;

  DotsAndBoxesLogic() {
    initGame();
  }

  void initGame() {
    horizontalEdges = List.generate(rows + 1, (_) => List.generate(cols, (_) => false));
    verticalEdges = List.generate(rows, (_) => List.generate(cols + 1, (_) => false));
    boxes = List.generate(rows, (_) => List.generate(cols, (_) => null));
    isPlayer1Turn = true;
    player1Score = 0;
    player2Score = 0;
  }

  bool makeMove(bool isHorizontal, int r, int c) {
    if (isHorizontal) {
      if (horizontalEdges[r][c]) {
        return false;
      }
      horizontalEdges[r][c] = true;
    } else {
      if (verticalEdges[r][c]) {
        return false;
      }
      verticalEdges[r][c] = true;
    }

    bool boxCaptured = _checkAndCaptureBoxes(isHorizontal, r, c);
    
    if (!boxCaptured) {
      isPlayer1Turn = !isPlayer1Turn;
    }

    return true;
  }

  bool _checkAndCaptureBoxes(bool isHorizontal, int r, int c) {
    bool captured = false;
    int currentPlayer = isPlayer1Turn ? 1 : 2;

    if (isHorizontal) {
      // Check box above
      if (r > 0 && _isBoxComplete(r - 1, c)) {
        boxes[r - 1][c] = currentPlayer;
        _updateScore(currentPlayer);
        captured = true;
      }
      // Check box below
      if (r < rows && _isBoxComplete(r, c)) {
        boxes[r][c] = currentPlayer;
        _updateScore(currentPlayer);
        captured = true;
      }
    } else {
      // Check box left
      if (c > 0 && _isBoxComplete(r, c - 1)) {
        boxes[r][c - 1] = currentPlayer;
        _updateScore(currentPlayer);
        captured = true;
      }
      // Check box right
      if (c < cols && _isBoxComplete(r, c)) {
        boxes[r][c] = currentPlayer;
        _updateScore(currentPlayer);
        captured = true;
      }
    }
    return captured;
  }

  bool _isBoxComplete(int r, int c) {
    if (r < 0 || r >= rows || c < 0 || c >= cols) {
      return false;
    }
    return horizontalEdges[r][c] &&
           horizontalEdges[r + 1][c] &&
           verticalEdges[r][c] &&
           verticalEdges[r][c + 1];
  }

  void _updateScore(int player) {
    if (player == 1) {
      player1Score++;
    } else {
      player2Score++;
    }
  }

  bool isGameOver() {
    return player1Score + player2Score == rows * cols;
  }

  void makeBotMove() {
    if (isGameOver()) {
      return;
    }

    // Simple bot: try to capture a box, otherwise random
    List<Move> availableMoves = _getAvailableMoves();
    
    // 1. Try to complete a box
    for (var move in availableMoves) {
      if (_wouldCompleteBox(move)) {
        makeMove(move.isHorizontal, move.r, move.c);
        if (!isPlayer1Turn) {
          makeBotMove(); // Bot gets another turn if it captured a box
        }
        return;
      }
    }

    // 2. Random move
    if (availableMoves.isNotEmpty) {
      var move = availableMoves[Random().nextInt(availableMoves.length)];
      makeMove(move.isHorizontal, move.r, move.c);
      if (!isPlayer1Turn) {
        makeBotMove();
      }
    }
  }

  List<Move> _getAvailableMoves() {
    List<Move> moves = [];
    for (int r = 0; r <= rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (!horizontalEdges[r][c]) moves.add(Move(true, r, c));
      }
    }
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c <= cols; c++) {
        if (!verticalEdges[r][c]) moves.add(Move(false, r, c));
      }
    }
    return moves;
  }

  bool _wouldCompleteBox(Move move) {
    // Temporary apply move and check
    bool captured = false;
    if (move.isHorizontal) {
      horizontalEdges[move.r][move.c] = true;
      if (move.r > 0 && _isBoxComplete(move.r - 1, move.c)) {
        captured = true;
      }
      if (move.r < rows && _isBoxComplete(move.r, move.c)) {
        captured = true;
      }
      horizontalEdges[move.r][move.c] = false;
    } else {
      verticalEdges[move.r][move.c] = true;
      if (move.c > 0 && _isBoxComplete(move.r, move.c - 1)) {
        captured = true;
      }
      if (move.c < cols && _isBoxComplete(move.r, move.c)) {
        captured = true;
      }
      verticalEdges[move.r][move.c] = false;
    }
    return captured;
  }
}

class Move {
  final bool isHorizontal;
  final int r;
  final int c;
  Move(this.isHorizontal, this.r, this.c);
}
