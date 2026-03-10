import 'dart:math';

class Point {
  final int row;
  final int col;

  const Point(this.row, this.col);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Point && runtimeType == other.runtimeType && row == other.row && col == other.col;

  @override
  int get hashCode => row.hashCode ^ col.hashCode;
}

class WordLocation {
  final String word;
  final List<Point> path;
  bool isFound = false;

  WordLocation(this.word, this.path);
}

class WordSearchLogic {
  static const int gridSize = 10;
  List<List<String>> grid = [];
  List<WordLocation> wordsToFind = [];
  Set<Point> foundPoints = {};

  final List<String> _wordPool = [
    'FLUTTER', 'DART', 'WIDGET', 'STATE', 'BUILD', 'MOBILE',
    'GAMEX', 'PUZZLE', 'LOGIC', 'SCREEN', 'CODE', 'APP',
    'BERRY', 'BEANS', 'DESIGN', 'COLOR', 'THEME', 'BUTTON'
  ];

  void startNewGame() {
    grid = List.generate(gridSize, (_) => List.filled(gridSize, ''));
    wordsToFind = [];
    foundPoints = {};

    final random = Random();
    List<String> pool = List.from(_wordPool)..shuffle(random);
    
    // Try to place 5-6 words
    int numWordsToPlace = 5 + random.nextInt(2);
    
    for (int i = 0; i < numWordsToPlace; i++) {
        _placeWord(pool[i], random);
    }
    
    // Fill empty spots with random characters
    const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    for (int r = 0; r < gridSize; r++) {
       for (int c = 0; c < gridSize; c++) {
          if (grid[r][c] == '') {
             grid[r][c] = letters[random.nextInt(letters.length)];
          }
       }
    }
  }

  void _placeWord(String word, Random random) {
    // 0: right, 1: down, 2: diagonal down-right
    final directions = [
      const Point(0, 1), 
      const Point(1, 0), 
      const Point(1, 1),
      const Point(-1, 1), // Diagonal up-right
    ];

    int attempts = 0;
    while (attempts < 100) {
      Point dir = directions[random.nextInt(directions.length)];
      int startRow = random.nextInt(gridSize);
      int startCol = random.nextInt(gridSize);

      int endRow = startRow + dir.row * (word.length - 1);
      int endCol = startCol + dir.col * (word.length - 1);

      // Check bounds
      if (endRow >= 0 && endRow < gridSize && endCol >= 0 && endCol < gridSize) {
         bool canPlace = true;
         for (int i = 0; i < word.length; i++) {
            int r = startRow + dir.row * i;
            int c = startCol + dir.col * i;
            if (grid[r][c] != '' && grid[r][c] != word[i]) {
               canPlace = false;
               break;
            }
         }

         if (canPlace) {
            List<Point> path = [];
            for (int i = 0; i < word.length; i++) {
               int r = startRow + dir.row * i;
               int c = startCol + dir.col * i;
               grid[r][c] = word[i];
               path.add(Point(r, c));
            }
            wordsToFind.add(WordLocation(word, path));
            break;
         }
      }
      attempts++;
    }
  }

  bool checkPath(List<Point> selectedPath) {
    if (selectedPath.isEmpty) return false;

    for (var wl in wordsToFind) {
      if (wl.isFound) continue;
      
      // Check forward
      bool matchForward = false;
      if (wl.path.length == selectedPath.length) {
         matchForward = true;
         for (int i = 0; i < wl.path.length; i++) {
            if (wl.path[i] != selectedPath[i]) {
               matchForward = false;
               break;
            }
         }
      }
      
      // Check backward
      bool matchBackward = false;
      if (wl.path.length == selectedPath.length) {
         matchBackward = true;
         for (int i = 0; i < wl.path.length; i++) {
            if (wl.path[i] != selectedPath[selectedPath.length - 1 - i]) {
               matchBackward = false;
               break;
            }
         }
      }

      if (matchForward || matchBackward) {
         wl.isFound = true;
         foundPoints.addAll(wl.path);
         return true;
      }
    }
    return false;
  }

  bool get isGameOver => wordsToFind.every((w) => w.isFound);
}
