import 'dart:math';
import '../../core/models/game_meta.dart';

class CrosswordClue {
  final String word;
  final String clue;
  final int startRow;
  final int startCol;
  final bool isAcross; // true=across, false=down
  final int number;

  CrosswordClue({
    required this.word,
    required this.clue,
    required this.startRow,
    required this.startCol,
    required this.isAcross,
    required this.number,
  });
}

class CrosswordLogic {
  static const int gridSize = 7;
  
  late List<List<String?>> solutionGrid; // null = black cell
  late List<List<String>> playerGrid; // '' = empty, letter = filled
  late List<CrosswordClue> clues;
  bool isGameOver = false;
  GameDifficulty difficulty;

  // Word bank with clues organized by length
  static const Map<String, String> wordBank = {
    'CODE': 'Programs are made of this',
    'DART': 'Flutter\'s language',
    'APP': 'Mobile software',
    'BUG': 'Software defect',
    'API': 'Interface for systems',
    'GIT': 'Version control tool',
    'WEB': 'Internet platform',
    'LOG': 'Record of events',
    'CPU': 'Brain of a computer',
    'RAM': 'Fast temporary memory',
    'SQL': 'Database query language',
    'HTML': 'Web page structure',
    'CSS': 'Web page styling',
    'LOOP': 'Repeating code block',
    'DATA': 'Information stored',
    'NODE': 'Point in a network',
    'BYTE': 'Eight bits',
    'LINK': 'Connection between pages',
    'HASH': 'One-way encryption',
    'PORT': 'Network endpoint number',
    'JAVA': 'Coffee-named language',
    'RUST': 'Safe systems language',
    'VOID': 'Returns nothing',
    'BOOL': 'True or false type',
    'HEAP': 'Dynamic memory area',
    'PUSH': 'Add to stack',
    'PULL': 'Fetch latest changes',
    'PING': 'Network test signal',
    'ICON': 'Small symbol image',
    'FONT': 'Text style family',
    'PIXEL': 'Smallest screen dot',
    'STACK': 'Last-in first-out',
    'CACHE': 'Fast data storage',
    'DEBUG': 'Fix code errors',
    'CLOUD': 'Remote server service',
    'REACT': 'Facebook\'s UI library',
    'SWIFT': 'Apple\'s language',
    'LINUX': 'Open source OS',
    'AGILE': 'Iterative dev method',
    'TOKEN': 'Auth credential piece',
    'PROXY': 'Network intermediary',
    'REGEX': 'Pattern matching tool',
  };

  CrosswordLogic({this.difficulty = GameDifficulty.medium}) {
    initGame();
  }

  int _wordCount() {
    switch (difficulty) {
      case GameDifficulty.easy:
        return 3;
      case GameDifficulty.medium:
        return 5;
      case GameDifficulty.hard:
        return 7;
    }
  }

  int _hintLetters() {
    switch (difficulty) {
      case GameDifficulty.easy:
        return 5;
      case GameDifficulty.medium:
        return 2;
      case GameDifficulty.hard:
        return 0;
    }
  }

  void initGame() {
    solutionGrid = List.generate(gridSize, (_) => List.generate(gridSize, (_) => null));
    playerGrid = List.generate(gridSize, (_) => List.generate(gridSize, (_) => ''));
    clues = [];
    isGameOver = false;
    _generatePuzzle();
  }

  void _generatePuzzle() {
    final random = Random();
    int targetWords = _wordCount();

    // Get available words and shuffle
    List<MapEntry<String, String>> availableWords = wordBank.entries.toList()..shuffle(random);

    int clueNumber = 1;
    List<MapEntry<String, String>> placedWords = [];

    // Place first word horizontally in a central area
    if (availableWords.isNotEmpty) {
      var first = availableWords.removeAt(0);
      String word = first.key;
      int startCol = (gridSize - word.length) ~/ 2;
      int startRow = gridSize ~/ 2;

      if (startCol >= 0 && startCol + word.length <= gridSize) {
        _placeWord(word, startRow, startCol, true);
        clues.add(CrosswordClue(
          word: word, clue: first.value,
          startRow: startRow, startCol: startCol,
          isAcross: true, number: clueNumber++,
        ));
        placedWords.add(first);
      }
    }

    // Try to place more words intersecting existing ones
    int attempts = 0;
    int maxAttempts = availableWords.length * 5;

    while (placedWords.length < targetWords && attempts < maxAttempts && availableWords.isNotEmpty) {
      attempts++;
      var entry = availableWords[random.nextInt(availableWords.length)];
      String word = entry.key;

      // Try to find an intersection with an already-placed letter
      bool placed = false;

      for (int wi = 0; wi < word.length && !placed; wi++) {
        String letter = word[wi];

        // Find this letter in the grid
        for (int r = 0; r < gridSize && !placed; r++) {
          for (int c = 0; c < gridSize && !placed; c++) {
            if (solutionGrid[r][c] == letter) {
              // Try placing vertically (if intersection cell was from a horizontal word)
              int startRow = r - wi;
              if (_canPlaceWord(word, startRow, c, false)) {
                _placeWord(word, startRow, c, false);
                clues.add(CrosswordClue(
                  word: word, clue: entry.value,
                  startRow: startRow, startCol: c,
                  isAcross: false, number: clueNumber++,
                ));
                placedWords.add(entry);
                availableWords.remove(entry);
                placed = true;
              }

              // Try placing horizontally (if intersection cell was from a vertical word)
              int startCol = c - wi;
              if (!placed && _canPlaceWord(word, r, startCol, true)) {
                _placeWord(word, r, startCol, true);
                clues.add(CrosswordClue(
                  word: word, clue: entry.value,
                  startRow: r, startCol: startCol,
                  isAcross: true, number: clueNumber++,
                ));
                placedWords.add(entry);
                availableWords.remove(entry);
                placed = true;
              }
            }
          }
        }
      }
    }

    // Add hints (pre-fill some letters)
    int hints = _hintLetters();
    List<List<int>> letterCells = [];
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (solutionGrid[r][c] != null) {
          letterCells.add([r, c]);
        }
      }
    }
    letterCells.shuffle(random);
    for (int i = 0; i < hints && i < letterCells.length; i++) {
      int r = letterCells[i][0];
      int c = letterCells[i][1];
      playerGrid[r][c] = solutionGrid[r][c]!;
    }
  }

  bool _canPlaceWord(String word, int startRow, int startCol, bool isAcross) {
    if (startRow < 0 || startCol < 0) return false;

    for (int i = 0; i < word.length; i++) {
      int r = isAcross ? startRow : startRow + i;
      int c = isAcross ? startCol + i : startCol;

      if (r < 0 || r >= gridSize || c < 0 || c >= gridSize) return false;

      String? existing = solutionGrid[r][c];
      if (existing != null && existing != word[i]) return false;

      // Check perpendicular neighbors (avoid creating unintended words)
      if (existing == null) {
        if (isAcross) {
          // Check above and below
          if (r > 0 && solutionGrid[r - 1][c] != null) return false;
          if (r < gridSize - 1 && solutionGrid[r + 1][c] != null) return false;
        } else {
          // Check left and right
          if (c > 0 && solutionGrid[r][c - 1] != null) return false;
          if (c < gridSize - 1 && solutionGrid[r][c + 1] != null) return false;
        }
      }
    }

    // Check before and after the word
    if (isAcross) {
      if (startCol > 0 && solutionGrid[startRow][startCol - 1] != null) return false;
      if (startCol + word.length < gridSize && solutionGrid[startRow][startCol + word.length] != null) return false;
    } else {
      if (startRow > 0 && solutionGrid[startRow - 1][startCol] != null) return false;
      if (startRow + word.length < gridSize && solutionGrid[startRow + word.length][startCol] != null) return false;
    }

    return true;
  }

  void _placeWord(String word, int startRow, int startCol, bool isAcross) {
    for (int i = 0; i < word.length; i++) {
      int r = isAcross ? startRow : startRow + i;
      int c = isAcross ? startCol + i : startCol;
      solutionGrid[r][c] = word[i];
    }
  }

  bool setCell(int r, int c, String letter) {
    if (isGameOver || solutionGrid[r][c] == null) return false;

    playerGrid[r][c] = letter.toUpperCase();
    _checkWin();
    return true;
  }

  void clearCell(int r, int c) {
    if (isGameOver || solutionGrid[r][c] == null) return;
    playerGrid[r][c] = '';
  }

  void _checkWin() {
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (solutionGrid[r][c] != null) {
          if (playerGrid[r][c] != solutionGrid[r][c]) return;
        }
      }
    }
    isGameOver = true;
  }

  bool isCellCorrect(int r, int c) {
    if (solutionGrid[r][c] == null || playerGrid[r][c].isEmpty) return true;
    return playerGrid[r][c] == solutionGrid[r][c];
  }

  int? getClueNumberAt(int r, int c) {
    for (var clue in clues) {
      if (clue.startRow == r && clue.startCol == c) {
        return clue.number;
      }
    }
    return null;
  }
}
