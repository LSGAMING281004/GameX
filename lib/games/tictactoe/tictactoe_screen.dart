import 'package:flutter/material.dart';
import '../../core/models/game_meta.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import 'tictactoe_logic.dart';

class TicTacToeScreen extends StatefulWidget {
  final GameMode mode;
  
  const TicTacToeScreen({super.key, required this.mode});

  @override
  State<TicTacToeScreen> createState() => _TicTacToeScreenState();
}

class _TicTacToeScreenState extends State<TicTacToeScreen> {
  final TicTacToeLogic _logic = TicTacToeLogic();
  
  // Track bot playing state so the user can't click while the bot "thinks"
  bool _isBotThinking = false;

  void _handleTap(int index) async {
    if (_isBotThinking || _logic.board[index] != Player.empty || _logic.winner != null || _logic.isDraw) {
      return;
    }

    setState(() {
      _logic.makeMove(index);
    });

    if (widget.mode == GameMode.playWithBot && _logic.winner == null && !_logic.isDraw) {
      // It's the bot's turn
      setState(() {
        _isBotThinking = true;
      });

      // Artificial delay for realism
      await Future.delayed(const Duration(milliseconds: 600));

      if (mounted) {
        final botMove = _logic.getBestBotMove();
        if (botMove != -1) {
            setState(() {
                _logic.makeMove(botMove);
                _isBotThinking = false;
            });
        }
      }
    }
  }

  void _resetGame() {
    setState(() {
      _logic.reset();
      _isBotThinking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    String statusMessage;
    if (_logic.winner != null) {
      statusMessage = "Player ${_logic.winner == Player.x ? 'X' : 'O'} Wins!";
    } else if (_logic.isDraw) {
      statusMessage = "It's a Draw!";
    } else {
      String currentPlayerStr = _logic.currentPlayer == Player.x ? 'X' : 'O';
      if (widget.mode == GameMode.playWithBot && _logic.currentPlayer == Player.o) {
        statusMessage = "Bot (O) is thinking...";
      } else {
        statusMessage = "Player $currentPlayerStr's Turn";
      }
    }

    return GameLayoutWrapper(
      title: 'Tic-Tac-Toe',
      onReset: _resetGame,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500), // Makes it responsive and neat on tablets/web
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Text(
                    statusMessage,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 48),
                AspectRatio(
                  aspectRatio: 1,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: 9,
                    itemBuilder: (context, index) {
                      return _buildGridCell(index);
                    },
                  ),
                ),
                 const SizedBox(height: 48),
                 if (_logic.winner != null || _logic.isDraw)
                    ElevatedButton.icon(
                        onPressed: _resetGame, 
                        icon: const Icon(Icons.replay),
                        label: const Text('Play Again', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                        ),
                    )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGridCell(int index) {
    final player = _logic.board[index];
    
    // Highlight winning cells if needed (skipped for simplicity in this MVP)
    
    return GestureDetector(
      onTap: () => _handleTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
             color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
             width: 1.5,
          ),
        ),
        child: Center(
          child: player == Player.empty
              ? null
              : AnimatedScale(
                  scale: 1.0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.elasticOut,
                  child: Text(
                    player == Player.x ? 'X' : 'O',
                    style: TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.bold,
                      color: player == Player.x 
                          ? const Color(0xFF00D2FF)  // Neon Blue
                          : const Color(0xFFFF0055), // Neon Red
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
