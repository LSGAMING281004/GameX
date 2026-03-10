import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import 'memory_logic.dart';

class MemoryGameScreen extends StatefulWidget {
  const MemoryGameScreen({super.key});

  @override
  State<MemoryGameScreen> createState() => _MemoryGameScreenState();
}

class _MemoryGameScreenState extends State<MemoryGameScreen> {
  final MemoryGameLogic _logic = MemoryGameLogic();

  @override
  void initState() {
    super.initState();
    _logic.setupGame();
  }

  void _resetGame() {
    setState(() {
      _logic.setupGame();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameLayoutWrapper(
      title: 'Memory Match',
      onReset: _resetGame,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildScoreHeader(),
                const SizedBox(height: 24),
                LayoutBuilder(
                  builder: (context, constraints) {
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: _logic.cards.length,
                      itemBuilder: (context, index) {
                        return _CardWidget(
                          card: _logic.cards[index],
                          onTap: () {
                            _logic.onCardTap(index, () {
                              if (mounted) setState(() {});
                            });
                          },
                        );
                      },
                    );
                  },
                ),
                if (_logic.isGameOver) _buildWinMessage(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScoreHeader() {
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
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatColumn('Moves', _logic.moves.toString()),
          _buildStatColumn('Found', '${_logic.pairsFound}/${_logic.cards.length ~/ 2}'),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildWinMessage() {
    return Padding(
      padding: const EdgeInsets.only(top: 24.0),
      child: Column(
        children: [
          Text(
            'Amazing! You won in ${_logic.moves} moves.',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.greenAccent,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _resetGame,
            icon: const Icon(Icons.replay),
            label: const Text('Play Again'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardWidget extends StatelessWidget {
  final MemoryCard card;
  final VoidCallback onTap;

  const _CardWidget({required this.card, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: card.isFaceUp || card.isMatched
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
              : Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: card.isMatched 
                ? Colors.greenAccent.withValues(alpha: 0.5) 
                : card.isFaceUp 
                    ? Theme.of(context).colorScheme.primary 
                    : Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            width: 2,
          ),
          boxShadow: [
            if (!card.isMatched)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Center(
          child: card.isFaceUp || card.isMatched
              ? Text(
                  card.content,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: card.isMatched ? Colors.greenAccent : Colors.white,
                  ),
                )
              : Icon(
                  Icons.question_mark,
                  size: 32,
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                ),
        ),
      ),
    );
  }
}
