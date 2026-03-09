import 'dart:math';

enum Player { x, o, empty }

class TicTacToeLogic {
  List<Player> board = List.generate(9, (_) => Player.empty);
  Player currentPlayer = Player.x;
  Player? winner;
  bool isDraw = false;

  void reset() {
    board = List.generate(9, (_) => Player.empty);
    currentPlayer = Player.x;
    winner = null;
    isDraw = false;
  }

  bool makeMove(int index) {
    if (board[index] != Player.empty || winner != null || isDraw) {
      return false; // Invalid move
    }

    board[index] = currentPlayer;
    _checkWinner();
    if (winner == null && !isDraw) {
      currentPlayer = currentPlayer == Player.x ? Player.o : Player.x;
      return true; // Move successful, game continues
    }
    return true; // Move successful, game ended
  }

  void _checkWinner() {
    const winningCombinations = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // rows
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // collumns
      [0, 4, 8], [2, 4, 6]             // diagonals
    ];

    for (var combo in winningCombinations) {
      if (board[combo[0]] != Player.empty &&
          board[combo[0]] == board[combo[1]] &&
          board[combo[1]] == board[combo[2]]) {
        winner = board[combo[0]];
        return;
      }
    }

    if (!board.contains(Player.empty)) {
      isDraw = true;
    }
  }

  // A very basic randomized AI for the bot
  int getBestBotMove() {
    // 1. Check if AI can win in the next move
    for (int i = 0; i < 9; i++) {
        if (board[i] == Player.empty) {
            board[i] = currentPlayer;
            _checkWinner();
            board[i] = Player.empty; // undo
            if (winner == currentPlayer) {
                winner = null; // Reset winner state 
                return i;
            }
            winner = null;
            isDraw = false;
        }
    }

    // 2. Check if the opponent can win in the next move, and block them
    Player opponent = currentPlayer == Player.x ? Player.o : Player.x;
    for (int i = 0; i < 9; i++) {
        if (board[i] == Player.empty) {
            board[i] = opponent;
            _checkWinner();
            board[i] = Player.empty; // undo
            if (winner == opponent) {
                winner = null; // Reset winner state
                return i;
            }
            winner = null;
            isDraw = false;
        }
    }

    // 3. Take center if available
    if (board[4] == Player.empty) {
        return 4;
    }

    // 4. Random available move
    List<int> availableMoves = [];
    for (int i = 0; i < 9; i++) {
      if (board[i] == Player.empty) {
        availableMoves.add(i);
      }
    }
    
    if (availableMoves.isNotEmpty) {
       final random = Random();
       return availableMoves[random.nextInt(availableMoves.length)];
    }

    return -1; // Should not reach here if not draw
  }
}
