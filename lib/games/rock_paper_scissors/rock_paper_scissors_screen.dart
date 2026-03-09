import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import 'rock_paper_scissors_logic.dart';

class RockPaperScissorsScreen extends StatefulWidget {
  const RockPaperScissorsScreen({super.key});

  @override
  State<RockPaperScissorsScreen> createState() => _RockPaperScissorsScreenState();
}

class _RockPaperScissorsScreenState extends State<RockPaperScissorsScreen> {
  final RockPaperScissorsLogic _logic = RockPaperScissorsLogic();
  bool _isBotThinking = false;

  void _handleChoice(Choice choice) async {
    if (_isBotThinking || _logic.result != GameResult.none) return;

    setState(() {
      _isBotThinking = true;
    });

    // Simulated bot thinking delay
    await Future.delayed(const Duration(milliseconds: 800));

    if (mounted) {
      setState(() {
        _logic.play(choice);
        _isBotThinking = false;
      });
    }
  }

  void _resetGame() {
    setState(() {
      _logic.reset();
      _isBotThinking = false;
    });
  }

  String _getResultMessage() {
    switch (_logic.result) {
      case GameResult.win:
        return "You Won! 🎉";
      case GameResult.loss:
        return "Bot Won! 🤖";
      case GameResult.draw:
        return "It's a Draw! 🤝";
      default:
        return _isBotThinking ? "Bot is thinking..." : "Your Turn!";
    }
  }

  IconData _getChoiceIcon(Choice choice) {
    switch (choice) {
      case Choice.rock:
        return Icons.front_hand; // Representing a fist/rock
      case Choice.paper:
        return Icons.note; // Representing paper
      case Choice.scissors:
        return Icons.content_cut;
      default:
        return Icons.question_mark;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameLayoutWrapper(
      title: 'Rock Paper Scissors',
      onReset: _resetGame,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Status Message
              _buildStatusHeader(),
              const SizedBox(height: 50),

              // Game Area (Choices)
              _buildBattleArea(),
              const SizedBox(height: 60),

              // Player Choices
              if (_logic.result == GameResult.none && !_isBotThinking)
                _buildPlayerChoices()
              else if (_logic.result != GameResult.none)
                _buildPlayAgainButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Text(
        _getResultMessage(),
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
      ),
    );
  }

  Widget _buildBattleArea() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildChoiceComparison('YOU', _logic.userChoice, Colors.blueAccent),
        const Text(
          'VS',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color: Colors.white24,
            fontStyle: FontStyle.italic,
          ),
        ),
        _buildChoiceComparison('BOT', _logic.botChoice, Colors.redAccent),
      ],
    );
  }

  Widget _buildChoiceComparison(String label, Choice choice, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 16),
        AnimatedScale(
          scale: choice != Choice.none ? 1.0 : 0.8,
          duration: const Duration(milliseconds: 300),
          curve: Curves.elasticOut,
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(color: color.withValues(alpha: 0.5), width: 3),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.2),
                  blurRadius: 20,
                  spreadRadius: 2,
                )
              ],
            ),
            child: Icon(
              _getChoiceIcon(choice),
              size: 50,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          choice == Choice.none ? '?' : choice.toString().split('.').last.toUpperCase(),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildPlayerChoices() {
    return Wrap(
      spacing: 20,
      runSpacing: 20,
      alignment: WrapAlignment.center,
      children: [
        _buildChoiceButton(Choice.rock, 'ROCK', Icons.front_hand, const Color(0xFF00D2FF)),
        _buildChoiceButton(Choice.paper, 'PAPER', Icons.note, const Color(0xFF6C63FF)),
        _buildChoiceButton(Choice.scissors, 'SCISSORS', Icons.content_cut, const Color(0xFFFF0055)),
      ],
    );
  }

  Widget _buildChoiceButton(Choice choice, String label, IconData icon, Color color) {
    return InkWell(
      onTap: () => _handleChoice(choice),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 100,
        height: 130,
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayAgainButton() {
    return ElevatedButton.icon(
      onPressed: _resetGame,
      icon: const Icon(Icons.refresh),
      label: const Text('Play Again', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      style: ElevatedButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }
}
