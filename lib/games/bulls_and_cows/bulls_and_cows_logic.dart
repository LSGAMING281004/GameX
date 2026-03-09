import 'dart:math';

class BullsAndCowsLogic {
  static const int numberLength = 4;
  late String secretCode;
  List<GuessResult> guesses = [];
  bool isSolved = false;

  BullsAndCowsLogic() {
    initGame();
  }

  void initGame() {
    secretCode = _generateSecretCode();
    guesses = [];
    isSolved = false;
  }

  String _generateSecretCode() {
    final random = Random();
    List<int> digits = List.generate(10, (index) => index);
    digits.shuffle(random);
    return digits.take(numberLength).join();
  }

  GuessResult submitGuess(String guess) {
    int bulls = 0;
    int cows = 0;

    for (int i = 0; i < numberLength; i++) {
      if (guess[i] == secretCode[i]) {
        bulls++;
      } else if (secretCode.contains(guess[i])) {
        cows++;
      }
    }

    final result = GuessResult(guess: guess, bulls: bulls, cows: cows);
    guesses.insert(0, result); // Add to the top of the list

    if (bulls == numberLength) {
      isSolved = true;
    }

    return result;
  }
}

class GuessResult {
  final String guess;
  final int bulls;
  final int cows;

  GuessResult({required this.guess, required this.bulls, required this.cows});
}
