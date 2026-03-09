import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import 'number_guessing_logic.dart';

class NumberGuessingScreen extends StatefulWidget {
  const NumberGuessingScreen({super.key});

  @override
  State<NumberGuessingScreen> createState() => _NumberGuessingScreenState();
}

class _NumberGuessingScreenState extends State<NumberGuessingScreen> {
  final NumberGuessingLogic _logic = NumberGuessingLogic();
  final TextEditingController _controller = TextEditingController();
  String _message = 'I have chosen a number between 1 and 100.';
  Color _messageColor = Colors.white;

  @override
  void initState() {
    super.initState();
    _logic.startGame();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _resetGame() {
    setState(() {
      _logic.startGame();
      _controller.clear();
      _message = 'I have chosen a number between 1 and 100.';
      _messageColor = Colors.white;
    });
  }

  void _handleGuess() {
    final int? guess = int.tryParse(_controller.text);
    if (guess == null) return;

    setState(() {
      final result = _logic.makeGuess(guess);
      switch (result) {
        case GuessResult.tooHigh:
          _message = 'Too High! Try a smaller number.';
          _messageColor = Colors.orangeAccent;
          break;
        case GuessResult.tooLow:
          _message = 'Too Low! Try a larger number.';
          _messageColor = Colors.blueAccent;
          break;
        case GuessResult.correct:
          _message = 'CORRECT! You found it in ${_logic.attempts} attempts.';
          _messageColor = Colors.greenAccent;
          break;
        case GuessResult.invalid:
          _message = 'Please enter a number between 1 and 100.';
          _messageColor = Colors.redAccent;
          break;
      }
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameLayoutWrapper(
      title: 'Number Guessing',
      onReset: _resetGame,
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 32),
                  _buildInputArea(),
                  const SizedBox(height: 32),
                  _buildHistoryList(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
              _logic.isGameOver ? Icons.emoji_events : Icons.help_outline,
              size: 64,
              color: _messageColor,
          ),
          const SizedBox(height: 16),
          Text(
            _message,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _messageColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Column(
      children: [
        TextField(
          controller: _controller,
          keyboardType: TextInputType.number,
          enabled: !_logic.isGameOver,
          onSubmitted: (_) => _handleGuess(),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            hintText: 'Enter your guess',
            filled: true,
            fillColor: Theme.of(context).cardTheme.color,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 20),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _logic.isGameOver ? _resetGame : _handleGuess,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: _logic.isGameOver 
                  ? Theme.of(context).colorScheme.primary 
                  : Theme.of(context).colorScheme.secondary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(
              _logic.isGameOver ? 'Play Again' : 'Check Guess',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Guess History',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white70),
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _logic.guessHistory.length,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final guess = _logic.guessHistory[index];
            final isCorrect = guess == _logic.targetNumber;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color?.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Guess ${_logic.guessHistory.length - index}',
                    style: const TextStyle(color: Colors.white60),
                  ),
                  Text(
                    guess.toString(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isCorrect ? Colors.greenAccent : Colors.white,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
