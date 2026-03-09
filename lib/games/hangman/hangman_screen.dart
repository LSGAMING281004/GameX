import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import 'hangman_logic.dart';

class HangmanScreen extends StatefulWidget {
  const HangmanScreen({super.key});

  @override
  State<HangmanScreen> createState() => _HangmanScreenState();
}

class _HangmanScreenState extends State<HangmanScreen> {
  final HangmanLogic _logic = HangmanLogic();

  @override
  void initState() {
    super.initState();
    _logic.startGame();
  }

  void _resetGame() {
    setState(() {
      _logic.startGame();
    });
  }

  void _handleGuess(String letter) {
    if (_logic.makeGuess(letter)) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameLayoutWrapper(
      title: 'Hangman',
      onReset: _resetGame,
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHangmanFigure(),
                  const SizedBox(height: 32),
                  _buildWordDisplay(),
                  const SizedBox(height: 32),
                  _buildKeyboard(),
                  const SizedBox(height: 16),
                  if (_logic.isGameOver) _buildStatusMessage(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHangmanFigure() {
    return CustomPaint(
      size: const Size(150, 180),
      painter: HangmanPainter(errors: 6 - _logic.remainingGuesses),
    );
  }

  Widget _buildWordDisplay() {
    return Text(
      _logic.displayWord,
      style: const TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        letterSpacing: 4,
        color: Colors.white,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildKeyboard() {
    const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: letters.length,
      itemBuilder: (context, index) {
        final letter = letters[index];
        final isGuessed = _logic.guessedLetters.contains(letter);
        final isCorrect = isGuessed && _logic.targetWord.contains(letter);
        
        return ElevatedButton(
          onPressed: _logic.isGameOver || isGuessed ? null : () => _handleGuess(letter),
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.zero,
            backgroundColor: isGuessed 
                ? (isCorrect ? Colors.green.withValues(alpha: 0.5) : Colors.red.withValues(alpha: 0.3))
                : Theme.of(context).cardTheme.color,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            elevation: isGuessed ? 0 : 4,
          ),
          child: Text(letter, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        );
      },
    );
  }

  Widget _buildStatusMessage() {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _logic.isWin ? Colors.greenAccent : Colors.redAccent,
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Text(
            _logic.isWin ? 'YOU WON! 🎉' : 'GAME OVER 💀',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: _logic.isWin ? Colors.greenAccent : Colors.redAccent,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Word was: ${_logic.targetWord}',
            style: const TextStyle(color: Colors.white70, fontSize: 18),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _resetGame,
            child: const Text('Play Again'),
          ),
        ],
      ),
    );
  }
}

class HangmanPainter extends CustomPainter {
  final int errors;
  HangmanPainter({required this.errors});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    // Gallows
    canvas.drawLine(Offset(size.width * 0.1, size.height), Offset(size.width * 0.6, size.height), paint); // Base
    canvas.drawLine(Offset(size.width * 0.35, size.height), Offset(size.width * 0.35, 0), paint); // Pole
    canvas.drawLine(Offset(size.width * 0.35, 0), Offset(size.width * 0.75, 0), paint); // Top Bar
    canvas.drawLine(Offset(size.width * 0.75, 0), Offset(size.width * 0.75, 20), paint); // Rope

    if (errors > 0) canvas.drawCircle(Offset(size.width * 0.75, 40), 20, paint); // Head
    if (errors > 1) canvas.drawLine(Offset(size.width * 0.75, 60), Offset(size.width * 0.75, 120), paint); // Body
    if (errors > 2) canvas.drawLine(Offset(size.width * 0.75, 80), Offset(size.width * 0.55, 100), paint); // Left Arm
    if (errors > 3) canvas.drawLine(Offset(size.width * 0.75, 80), Offset(size.width * 0.95, 100), paint); // Right Arm
    if (errors > 4) canvas.drawLine(Offset(size.width * 0.75, 120), Offset(size.width * 0.55, 150), paint); // Left Leg
    if (errors > 5) canvas.drawLine(Offset(size.width * 0.75, 120), Offset(size.width * 0.95, 150), paint); // Right Leg
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
