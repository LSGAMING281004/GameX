import 'dart:math';

enum SimonColor { red, green, blue, yellow }

class SimonSaysLogic {
  List<SimonColor> sequence = [];
  List<SimonColor> userSequence = [];
  bool isPlayingSequence = false;
  bool isGameOver = false;
  int score = 0;

  void initGame() {
    sequence = [];
    userSequence = [];
    isGameOver = false;
    score = 0;
    _addNewColor();
  }

  void _addNewColor() {
    final colors = SimonColor.values;
    sequence.add(colors[Random().nextInt(colors.length)]);
  }

  bool handleUserInput(SimonColor color) {
    if (isGameOver || isPlayingSequence) return false;

    userSequence.add(color);
    
    if (userSequence.last != sequence[userSequence.length - 1]) {
      isGameOver = true;
      return false;
    }

    if (userSequence.length == sequence.length) {
      score++;
      userSequence = [];
      _addNewColor();
      return true; // Round complete
    }

    return false; // Correct so far, sequence incomplete
  }

  void reset() {
    initGame();
  }
}
