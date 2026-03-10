import 'dart:math';

enum LetterState {
  initial,
  notInWord,
  wrongPosition,
  correct,
}

class WordleLogic {
  static const int maxGuesses = 6;
  static const int wordLength = 5;

  // A curated list of exactly 5-letter words for the game.
  // All words here are verified to be wordLength (5) characters.
  static const List<String> _wordList = [
    'APPLE', 'BRAVE', 'CRANE', 'DANCE', 'EAGLE', 'FLAME', 'GRAPE', 'HEART',
    'IMAGE', 'JUICE', 'KNIFE', 'LEMON', 'MONEY', 'NIGHT', 'OCEAN', 'PIZZA',
    'QUEEN', 'RIVER', 'SNAKE', 'TRAIN', 'UNIFY', 'VOICE', 'WATER', 'XENON',
    'YACHT', 'ZEBRA', 'GHOST', 'PLANT', 'SKILL', 'TRACK', 'BERRY', 'BEANS',
    'GAMES', 'LOGIC', 'SWORD', 'MAGIC', 'CROWN', 'LIGHT', 'CLOUD', 'STORM',
    'SPACE', 'EARTH', 'WORLD', 'PEACE', 'QUIET', 'SOUND', 'MUSIC', 'PIANO',
    'DRUMS', 'FLUTE', 'CELLO', 'BRASS', 'LASER', 'PIXEL', 'CLOCK', 'BLAZE',
    'FROST', 'GRIND', 'HONEY', 'IVORY', 'JUMPY', 'KARMA', 'LUNAR', 'MEDIC',
  ];

  late String _targetWord;
  List<String> guesses = [];
  String currentGuess = '';
  bool isGameOver = false;
  bool isGameWon = false;

  void startNewGame() {
    _targetWord = _wordList[Random().nextInt(_wordList.length)];
    guesses.clear();
    currentGuess = '';
    isGameOver = false;
    isGameWon = false;
  }

  void addLetter(String letter) {
    if (isGameOver || currentGuess.length >= wordLength) return;
    currentGuess += letter.toUpperCase();
  }

  void removeLetter() {
    if (isGameOver || currentGuess.isEmpty) return;
    currentGuess = currentGuess.substring(0, currentGuess.length - 1);
  }

  bool submitGuess() {
    if (isGameOver || currentGuess.length != wordLength) return false;
    
    // In a full game, we would check if it's a valid dictionary word here.
    // For this simplified version, we'll accept any 5-letter combination.

    guesses.add(currentGuess);
    
    if (currentGuess == _targetWord) {
      isGameWon = true;
      isGameOver = true;
    } else if (guesses.length >= maxGuesses) {
      isGameOver = true;
    }

    currentGuess = '';
    return true;
  }

  List<LetterState> evaluateGuess(String guess) {
    List<LetterState> states = List.filled(wordLength, LetterState.initial);
    if (guess.length != wordLength) return states;

    // Use a map to count remaining letters in target word (for yellow highlighting)
    Map<String, int> letterCounts = {};
    for (int i = 0; i < wordLength; i++) {
      String char = _targetWord[i];
      letterCounts[char] = (letterCounts[char] ?? 0) + 1;
    }

    // First pass: Find exact matches (green)
    for (int i = 0; i < wordLength; i++) {
      if (guess[i] == _targetWord[i]) {
        states[i] = LetterState.correct;
        letterCounts[guess[i]] = letterCounts[guess[i]]! - 1;
      }
    }

    // Second pass: Find wrong position matches (yellow) and not in word (grey)
    for (int i = 0; i < wordLength; i++) {
      if (states[i] == LetterState.correct) continue;

      if (_targetWord.contains(guess[i]) && (letterCounts[guess[i]] ?? 0) > 0) {
        states[i] = LetterState.wrongPosition;
        letterCounts[guess[i]] = letterCounts[guess[i]]! - 1;
      } else {
        states[i] = LetterState.notInWord;
      }
    }

    return states;
  }

  LetterState getKeyboardLetterState(String letter) {
    LetterState state = LetterState.initial;
    for (String guess in guesses) {
      List<LetterState> guessStates = evaluateGuess(guess);
      for (int i = 0; i < wordLength; i++) {
        if (guess[i] == letter) {
          if (guessStates[i] == LetterState.correct) {
            return LetterState.correct; // Correct overrides everything
          } else if (guessStates[i] == LetterState.wrongPosition && state != LetterState.correct) {
            state = LetterState.wrongPosition;
          } else if (guessStates[i] == LetterState.notInWord && state == LetterState.initial) {
            state = LetterState.notInWord;
          }
        }
      }
    }
    return state;
  }
  
  String get targetWord => _targetWord;
}
