import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import 'bulls_and_cows_logic.dart';

class BullsAndCowsScreen extends StatefulWidget {
  const BullsAndCowsScreen({super.key});

  @override
  State<BullsAndCowsScreen> createState() => _BullsAndCowsScreenState();
}

class _BullsAndCowsScreenState extends State<BullsAndCowsScreen> {
  final BullsAndCowsLogic _logic = BullsAndCowsLogic();
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _errorMessage = "";

  void _handleGuess() {
    String guess = _controller.text.trim();
    
    if (guess.length != 4 || !RegExp(r'^[0-9]+$').hasMatch(guess)) {
      setState(() {
        _errorMessage = "Enter a 4-digit number";
      });
      return;
    }

    // Check for unique digits if the rules imply that (typical for this game)
    if (guess.split('').toSet().length != 4) {
       setState(() {
        _errorMessage = "Digits must be unique";
      });
      return;
    }

    setState(() {
      _errorMessage = "";
      _logic.submitGuess(guess);
      _controller.clear();
      _focusNode.requestFocus();
    });
  }

  void _resetGame() {
    setState(() {
      _logic.initGame();
      _controller.clear();
      _errorMessage = "";
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameLayoutWrapper(
      title: 'Bulls and Cows',
      onReset: _resetGame,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                _buildInstructions(),
                const SizedBox(height: 30),
                _buildInputArea(),
                const SizedBox(height: 30),
                _buildGuessHistory(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstructions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Column(
        children: [
          Text("Guess the 4-digit secret code!", style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text("🐂 Bulls: Correct spot", style: TextStyle(fontSize: 12, color: Colors.greenAccent)),
              Text("🐄 Cows: Wrong spot", style: TextStyle(fontSize: 12, color: Colors.orangeAccent)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _controller,
                focusNode: _focusNode,
                keyboardType: TextInputType.number,
                maxLength: 4,
                enabled: !_logic.isSolved,
                style: const TextStyle(fontSize: 24, letterSpacing: 8, fontWeight: FontWeight.bold, color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Guess",
                  counterText: "",
                  errorText: _errorMessage.isEmpty ? null : _errorMessage,
                  filled: true,
                  fillColor: Colors.black12,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onSubmitted: (_) => _handleGuess(),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(
          height: 60,
          child: ElevatedButton(
            onPressed: _logic.isSolved ? null : _handleGuess,
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            child: const Icon(Icons.send),
          ),
        ),
      ],
    );
  }

  Widget _buildGuessHistory() {
    if (_logic.guesses.isEmpty) {
      return const Center(child: Text("Start guessing to see history!", style: TextStyle(color: Colors.white38)));
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _logic.guesses.length,
      itemBuilder: (context, index) {
        final result = _logic.guesses[index];
        final isWin = result.bulls == 4;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: isWin ? Colors.green.withValues(alpha: 0.2) : Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: isWin ? Colors.green : Colors.transparent),
          ),
          child: Row(
            children: [
              Text(
                "#${_logic.guesses.length - index}",
                style: const TextStyle(color: Colors.white30, fontSize: 12),
              ),
              const SizedBox(width: 20),
              Text(
                result.guess,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 4),
              ),
              const Spacer(),
              _buildResultPill("🐂 ${result.bulls}", Colors.greenAccent),
              const SizedBox(width: 10),
              _buildResultPill("🐄 ${result.cows}", Colors.orangeAccent),
            ],
          ),
        );
      },
    );
  }

  Widget _buildResultPill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)),
    );
  }
}
