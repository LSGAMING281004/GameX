import 'dart:math';

class NimLogic {
  List<int> piles = [3, 4, 5];
  bool isPlayerTurn = true;
  int? winner; // 1 for Player, 2 for Bot

  void reset() {
    piles = [3, 4, 5];
    isPlayerTurn = true;
    winner = null;
  }

  bool makeMove(int pileIndex, int count) {
    if (pileIndex < 0 || pileIndex >= piles.length || count <= 0 || count > piles[pileIndex] || winner != null) {
      return false;
    }

    piles[pileIndex] -= count;
    _checkWinner();
    
    if (winner == null) {
      isPlayerTurn = !isPlayerTurn;
    }
    
    return true;
  }

  void _checkWinner() {
    if (piles.every((p) => p == 0)) {
      winner = isPlayerTurn ? 1 : 2;
    }
  }

  // Optimal Nim strategy using Nim-sum (XOR sum of pile sizes)
  void makeBotMove() {
    if (winner != null) return;

    int nimSum = piles.reduce((a, b) => a ^ b);

    if (nimSum != 0) {
      // Find a pile where pile ^ nimSum < pile
      for (int i = 0; i < piles.length; i++) {
        int targetSize = piles[i] ^ nimSum;
        if (targetSize < piles[i]) {
          int countToRemove = piles[i] - targetSize;
          makeMove(i, countToRemove);
          return;
        }
      }
    }

    // If nimSum is 0, make a random move from a non-empty pile
    List<int> nonEmptyPiles = [];
    for (int i = 0; i < piles.length; i++) {
      if (piles[i] > 0) nonEmptyPiles.add(i);
    }

    if (nonEmptyPiles.isNotEmpty) {
      int pileIndex = nonEmptyPiles[Random().nextInt(nonEmptyPiles.length)];
      int countToRemove = Random().nextInt(piles[pileIndex]) + 1;
      makeMove(pileIndex, countToRemove);
    }
  }
}
