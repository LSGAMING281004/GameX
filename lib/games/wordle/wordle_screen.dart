import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import 'wordle_logic.dart';

class WordleScreen extends StatefulWidget {
  const WordleScreen({super.key});

  @override
  State<WordleScreen> createState() => _WordleScreenState();
}

class _WordleScreenState extends State<WordleScreen> {
  final WordleLogic _logic = WordleLogic();

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    setState(() {
      _logic.startNewGame();
    });
  }

  void _onKeyPress(String key) {
    if (_logic.isGameOver) return;

    setState(() {
      if (key == 'ENTER') {
        if (_logic.currentGuess.length == WordleLogic.wordLength) {
          if (!_logic.submitGuess()) {
            // Should show "Not in word list" here if dictionary checked
          }
          if (_logic.isGameOver) {
            _showGameOverDialog();
          }
        } else {
          // Show "Not enough letters"
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Not enough letters'),
              duration: Duration(seconds: 1),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      } else if (key == 'BACKSPACE') {
         if (_logic.currentGuess.isNotEmpty) {
           _logic.currentGuess = _logic.currentGuess.substring(0, _logic.currentGuess.length - 1);
         }
      } else {
         if (_logic.currentGuess.length < WordleLogic.wordLength) {
           _logic.currentGuess += key;
         }
      }
    });
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A3C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          _logic.isGameWon ? 'You Won! 🎉' : 'Game Over',
          style: TextStyle(
            color: _logic.isGameWon ? Colors.greenAccent : Colors.redAccent,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _logic.isGameWon
                  ? 'Guessed in ${_logic.guesses.length} tries.'
                  : 'The word was ${_logic.targetWord}.',
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                Navigator.pop(context);
                _startNewGame();
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Text('Play Again', style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getColorForState(LetterState state) {
    switch (state) {
      case LetterState.correct:
        return const Color(0xFF538D4E); // Green
      case LetterState.wrongPosition:
        return const Color(0xFFB59F3B); // Yellow
      case LetterState.notInWord:
        return const Color(0xFF3A3A3C); // Dark Grey
      case LetterState.initial:
        return Colors.transparent;
    }
  }

  Color _getKeyColor(String letter) {
    LetterState state = LetterState.initial;
    for (String guess in _logic.guesses) {
      List<LetterState> guessStates = _logic.evaluateGuess(guess);
      for (int i = 0; i < WordleLogic.wordLength; i++) {
        if (guess[i] == letter) {
          if (guessStates[i] == LetterState.correct) {
            state = LetterState.correct;
          } else if (guessStates[i] == LetterState.wrongPosition && state != LetterState.correct) {
            state = LetterState.wrongPosition;
          } else if (guessStates[i] == LetterState.notInWord && state == LetterState.initial) {
            state = LetterState.notInWord;
          }
        }
      }
    }

    if (state == LetterState.initial) return const Color(0xFF818384); // Default key color
    return _getColorForState(state);
  }

  Widget _buildGridRow(String word, List<LetterState>? states) {
    List<Widget> squares = [];
    for (int i = 0; i < WordleLogic.wordLength; i++) {
      String char = i < word.length ? word[i] : '';
      Color bgColor = states != null ? _getColorForState(states[i]) : Colors.transparent;
      Color borderColor = states != null ? bgColor : const Color(0xFF3A3A3C);
      
      squares.add(
        Container(
          width: 55,
          height: 55,
          margin: const EdgeInsets.all(4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bgColor,
            border: Border.all(color: borderColor, width: 2),
            borderRadius: BorderRadius.circular(8), // Add slight rounding for modern feel
          ),
          child: Text(
            char,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: squares,
    );
  }

  Widget _buildGrid() {
    List<Widget> rows = [];
    for (int i = 0; i < WordleLogic.maxGuesses; i++) {
      if (i < _logic.guesses.length) {
        // Guessed row
        String guess = _logic.guesses[i];
        rows.add(_buildGridRow(guess, _logic.evaluateGuess(guess)));
      } else if (i == _logic.guesses.length && !_logic.isGameOver) {
        // Current row
        rows.add(_buildGridRow(_logic.currentGuess, null));
      } else {
        // Empty row
        rows.add(_buildGridRow('', null));
      }
    }
    return Column(children: rows);
  }

  Widget _buildKeyboard() {
    final rows = [
      ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'],
      ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L'],
      ['ENTER', 'Z', 'X', 'C', 'V', 'B', 'N', 'M', 'BACKSPACE']
    ];

    return Column(
      children: rows.map((row) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: row.map((key) {
             bool isActionKey = key == 'ENTER' || key == 'BACKSPACE';
             double width = isActionKey ? 55 : 32;
             
             return Padding(
               padding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 4.0),
               child: Material(
                 color: _getKeyColor(key),
                 borderRadius: BorderRadius.circular(4),
                 child: InkWell(
                   onTap: () => _onKeyPress(key),
                   borderRadius: BorderRadius.circular(4),
                   child: Container(
                     width: width,
                     height: 50,
                     alignment: Alignment.center,
                     child: isActionKey
                        ? (key == 'BACKSPACE' ? const Icon(Icons.backspace_outlined, size: 20, color: Colors.white) : const Text('ENT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)))
                        : Text(
                            key,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                   ),
                 ),
               ),
             );
          }).toList(),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GameLayoutWrapper(
      title: 'Wordle',
      onReset: _startNewGame,
      child: Column(
        children: [
          const SizedBox(height: 20),
          _buildGrid(),
          const SizedBox(height: 20),
          _buildKeyboard(),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
