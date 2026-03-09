import 'dart:async';

class MemoryCard {
  final String content;
  bool isFaceUp;
  bool isMatched;

  MemoryCard({
    required this.content,
    this.isFaceUp = false,
    this.isMatched = false,
  });
}

class MemoryGameLogic {
  List<MemoryCard> cards = [];
  int? firstSelectedIndex;
  bool isProcessing = false;
  int moves = 0;
  int pairsFound = 0;

  void setupGame() {
    final List<String> contents = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H'];
    final List<String> gameContents = [...contents, ...contents];
    gameContents.shuffle();

    cards = gameContents.map((content) => MemoryCard(content: content)).toList();
    firstSelectedIndex = null;
    isProcessing = false;
    moves = 0;
    pairsFound = 0;
  }

  bool onCardTap(int index, Function onStateChange) {
    if (isProcessing || cards[index].isFaceUp || cards[index].isMatched) {
      return false;
    }

    cards[index].isFaceUp = true;
    onStateChange();

    if (firstSelectedIndex == null) {
      firstSelectedIndex = index;
    } else {
      moves++;
      isProcessing = true;
      final int firstIndex = firstSelectedIndex!;
      
      if (cards[firstIndex].content == cards[index].content) {
        // Match!
        cards[firstIndex].isMatched = true;
        cards[index].isMatched = true;
        pairsFound++;
        firstSelectedIndex = null;
        isProcessing = false;
        onStateChange();
      } else {
        // No match
        Timer(const Duration(milliseconds: 1000), () {
          cards[firstIndex].isFaceUp = false;
          cards[index].isFaceUp = false;
          firstSelectedIndex = null;
          isProcessing = false;
          onStateChange();
        });
      }
    }
    return true;
  }

  bool get isGameOver => pairsFound == (cards.length ~/ 2);
}
