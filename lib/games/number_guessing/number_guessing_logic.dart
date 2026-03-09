import 'dart:math';

enum GuessResult { tooHigh, tooLow, correct, invalid }

class NumberGuessingLogic {
  late int targetNumber;
  int attempts = 0;
  List<int> guessHistory = [];
  bool isGameOver = false;

  void startGame() {
    targetNumber = Random().nextInt(100) + 1;
    attempts = 0;
    guessHistory.clear();
    isGameOver = false;
  }

  GuessResult makeGuess(int guess) {
    if (isGameOver) return GuessResult.invalid;
    if (guess < 1 || guess > 100) return GuessResult.invalid;

    attempts++;
    guessHistory.insert(0, guess);

    if (guess == targetNumber) {
      isGameOver = true;
      return GuessResult.correct;
    } else if (guess > targetNumber) {
      return GuessResult.tooHigh;
    } else {
      return GuessResult.tooLow;
    }
  }
}
