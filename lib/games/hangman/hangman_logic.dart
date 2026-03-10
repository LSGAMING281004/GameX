import 'dart:math';

class HangmanLogic {
  static const List<String> wordBank = [
    'FLUTTER', 'DART', 'WIDGET', 'SCAFFOLD', 'ANDROID', 
    'KOTLIN', 'PYTHON', 'PROGRAM', 'MOBILE', 'PIXEL',
    'GAMEX', 'LOGIC', 'VECTOR', 'HUB', 'DESKTOP', 'SUN', 'MOON'
  ];

  late String targetWord;
  Set<String> guessedLetters = {};
  int remainingGuesses = 6;
  bool isGameOver = false;
  bool isWin = false;

  void startGame() {
    targetWord = wordBank[Random().nextInt(wordBank.length)].toUpperCase();
    guessedLetters.clear();
    remainingGuesses = 6;
    isGameOver = false;
    isWin = false;
  }

  bool makeGuess(String letter) {
    if (isGameOver || guessedLetters.contains(letter)) return false;

    guessedLetters.add(letter);

    if (!targetWord.contains(letter)) {
      remainingGuesses--;
    }

    _checkGameState();
    return true;
  }

  void _checkGameState() {
    if (remainingGuesses <= 0) {
      isGameOver = true;
      isWin = false;
    } else {
      bool allGuessed = true;
      for (int i = 0; i < targetWord.length; i++) {
        if (!guessedLetters.contains(targetWord[i])) {
          allGuessed = false;
          break;
        }
      }
      if (allGuessed) {
        isGameOver = true;
        isWin = true;
      }
    }
  }

  String get displayWord {
    return targetWord.split('').map((char) {
      return guessedLetters.contains(char) ? char : '_';
    }).join(' ');
  }
}
