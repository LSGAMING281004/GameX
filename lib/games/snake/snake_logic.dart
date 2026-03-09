import 'dart:async';
import 'dart:math';

enum SnakeDirection { up, down, left, right }

class SnakeGameLogic {
  static const int rowCount = 20;
  static const int colCount = 20;
  
  List<int> snake = [45, 44, 43];
  int food = 100;
  SnakeDirection direction = SnakeDirection.right;
  bool isGameOver = false;
  int score = 0;
  Timer? gameTimer;

  void startGame(Function onStateChange) {
    snake = [45, 44, 43];
    food = _generateNewFood();
    direction = SnakeDirection.right;
    isGameOver = false;
    score = 0;
    gameTimer?.cancel();
    gameTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      _moveSnake(onStateChange);
    });
  }

  void stopGame() {
    gameTimer?.cancel();
  }

  void changeDirection(SnakeDirection newDirection) {
    // Prevent 180-degree turns
    if (newDirection == SnakeDirection.up && direction != SnakeDirection.down ||
        newDirection == SnakeDirection.down && direction != SnakeDirection.up ||
        newDirection == SnakeDirection.left && direction != SnakeDirection.right ||
        newDirection == SnakeDirection.right && direction != SnakeDirection.left) {
      direction = newDirection;
    }
  }

  void _moveSnake(Function onStateChange) {
    if (isGameOver) return;

    int head = snake.first;
    int nextHead;

    switch (direction) {
      case SnakeDirection.up:
        nextHead = head - colCount;
        break;
      case SnakeDirection.down:
        nextHead = head + colCount;
        break;
      case SnakeDirection.left:
        nextHead = (head % colCount == 0) ? head + colCount - 1 : head - 1;
        break;
      case SnakeDirection.right:
        nextHead = (head % colCount == colCount - 1) ? head - colCount + 1 : head + 1;
        break;
    }

    // Wall collision (if you want to strictly avoid hitting walls, use this)
    // For "Simple Version" usually we wrap around or die. 
    // User said "Avoid hitting the wall", so let's treat walls as deadly if they don't wrap.
    // However, wrap-around is often more fun. I'll stick to deadly walls as per prompt.
    if (_isWallCollision(head, nextHead)) {
      _endGame(onStateChange);
      return;
    }

    if (snake.contains(nextHead)) {
      _endGame(onStateChange);
      return;
    }

    snake.insert(0, nextHead);

    if (nextHead == food) {
      score += 10;
      food = _generateNewFood();
    } else {
      snake.removeLast();
    }

    onStateChange();
  }

  bool _isWallCollision(int head, int nextHead) {
    if (direction == SnakeDirection.up && nextHead < 0) return true;
    if (direction == SnakeDirection.down && nextHead >= rowCount * colCount) return true;
    if (direction == SnakeDirection.left && head % colCount == 0 && nextHead == head - 1) return false; // wrap logic
    if (direction == SnakeDirection.right && head % colCount == colCount - 1 && nextHead == head + 1) return false; // wrap logic
    
    // Actually, "Avoid hitting the wall" implies no wrap around.
    if (direction == SnakeDirection.left && head % colCount == 0) return true;
    if (direction == SnakeDirection.right && head % colCount == colCount - 1) return true;
    
    return false;
  }

  int _generateNewFood() {
    final random = Random();
    int newFood = random.nextInt(rowCount * colCount);
    while (snake.contains(newFood)) {
      newFood = random.nextInt(rowCount * colCount);
    }
    return newFood;
  }

  void _endGame(Function onStateChange) {
    isGameOver = true;
    gameTimer?.cancel();
    onStateChange();
  }
}
