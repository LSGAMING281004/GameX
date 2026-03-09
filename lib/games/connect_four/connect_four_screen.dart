import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import 'connect_four_logic.dart';

class ConnectFourScreen extends StatefulWidget {
  const ConnectFourScreen({super.key});

  @override
  State<ConnectFourScreen> createState() => _ConnectFourScreenState();
}

class _ConnectFourScreenState extends State<ConnectFourScreen> {
  final ConnectFourLogic _logic = ConnectFourLogic();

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

  void _handleColumnTap(int col) {
    if (_logic.dropPiece(col)) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameLayoutWrapper(
      title: 'Connect Four',
      onReset: _resetGame,
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                   _buildStatusIndicator(),
                   const SizedBox(height: 32),
                   _buildBoard(),
                   if (_logic.winner != null || _logic.isDraw) _buildGameOver(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIndicator() {
     return Container(
       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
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
       child: Row(
         mainAxisSize: MainAxisSize.min,
         children: [
            Container(
               width: 24,
               height: 24,
               decoration: BoxDecoration(
                  color: _logic.currentPlayer == Player.red ? Colors.redAccent : Colors.yellowAccent,
                  shape: BoxShape.circle,
               ),
            ),
            const SizedBox(width: 16),
            Text(
               "${_logic.currentPlayer == Player.red ? 'Red' : 'Yellow'}'s Turn",
               style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
         ],
       ),
     );
  }

  Widget _buildBoard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade900,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: List.generate(ConnectFourLogic.rows, (r) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(ConnectFourLogic.cols, (c) {
              return GestureDetector(
                onTap: () => _handleColumnTap(c),
                child: Container(
                  width: 45,
                  height: 45,
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: _getCellColor(r, c),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.black26),
                    boxShadow: [
                      if (_logic.board[r][c] != Player.none)
                         BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                         )
                    ]
                  ),
                ),
              );
            }),
          );
        }),
      ),
    );
  }

  Color _getCellColor(int r, int c) {
    switch (_logic.board[r][c]) {
      case Player.red:
        return Colors.redAccent;
      case Player.yellow:
        return Colors.yellowAccent;
      case Player.none:
        return Colors.white10;
    }
  }

  Widget _buildGameOver() {
    return Padding(
      padding: const EdgeInsets.only(top: 32.0),
      child: Column(
        children: [
          Text(
            _logic.isDraw ? "It's a Draw!" : "${_logic.winner == Player.red ? 'Red' : 'Yellow'} Wins!",
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: _logic.isDraw ? Colors.white : (_logic.winner == Player.red ? Colors.redAccent : Colors.yellowAccent),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _resetGame,
            icon: const Icon(Icons.replay),
            label: const Text('New Game'),
            style: ElevatedButton.styleFrom(
               padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }
}
