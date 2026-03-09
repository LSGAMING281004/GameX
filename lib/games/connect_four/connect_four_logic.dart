enum Player { none, red, yellow }

class ConnectFourLogic {
  static const int rows = 6;
  static const int cols = 7;
  
  List<List<Player>> board = List.generate(
    rows, 
    (_) => List.generate(cols, (_) => Player.none)
  );
  
  Player currentPlayer = Player.red;
  Player? winner;
  bool isDraw = false;

  void startGame() {
    board = List.generate(rows, (_) => List.generate(cols, (_) => Player.none));
    currentPlayer = Player.red;
    winner = null;
    isDraw = false;
  }

  bool dropPiece(int col) {
    if (winner != null || isDraw) return false;
    
    // Find the lowest empty row in the column
    for (int r = rows - 1; r >= 0; r--) {
      if (board[r][col] == Player.none) {
        board[r][col] = currentPlayer;
        
        if (_checkWinner(r, col)) {
          winner = currentPlayer;
        } else if (_checkDraw()) {
          isDraw = true;
        } else {
          currentPlayer = (currentPlayer == Player.red) ? Player.yellow : Player.red;
        }
        return true;
      }
    }
    return false; // Column is full
  }

  bool _checkWinner(int r, int c) {
    Player p = board[r][c];
    
    // Horizontal
    int count = 1;
    for (int i = c + 1; i < cols && board[r][i] == p; i++) {
       count++;
    }
    for (int i = c - 1; i >= 0 && board[r][i] == p; i--) {
       count++;
    }
    if (count >= 4) return true;
    
    // Vertical
    count = 1;
    for (int i = r + 1; i < rows && board[i][c] == p; i++) {
       count++;
    }
    for (int i = r - 1; i >= 0 && board[i][c] == p; i--) {
       count++;
    }
    if (count >= 4) return true;
    
    // Diagonal \
    count = 1;
    for (int i = 1; r + i < rows && c + i < cols && board[r + i][c + i] == p; i++) {
       count++;
    }
    for (int i = 1; r - i >= 0 && c - i >= 0 && board[r - i][c - i] == p; i++) {
       count++;
    }
    if (count >= 4) return true;
    
    // Diagonal /
    count = 1;
    for (int i = 1; r + i < rows && c - i >= 0 && board[r + i][c - i] == p; i++) {
       count++;
    }
    for (int i = 1; r - i >= 0 && c + i < cols && board[r - i][c + i] == p; i++) {
       count++;
    }
    if (count >= 4) return true;
    
    return false;
  }

  bool _checkDraw() {
    for (int c = 0; c < cols; c++) {
      if (board[0][c] == Player.none) return false;
    }
    return true;
  }
}
