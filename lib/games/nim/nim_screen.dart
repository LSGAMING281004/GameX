import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import 'nim_logic.dart';

class NimScreen extends StatefulWidget {
  const NimScreen({super.key});

  @override
  State<NimScreen> createState() => _NimScreenState();
}

class _NimScreenState extends State<NimScreen> {
  final NimLogic _logic = NimLogic();
  int? _selectedPileIndex;
  int _selectedCount = 0;
  bool _isBotThinking = false;

  void _handleRemove() async {
    if (_selectedPileIndex == null || _selectedCount <= 0 || _isBotThinking || _logic.winner != null) {
      return;
    }

    setState(() {
      _logic.makeMove(_selectedPileIndex!, _selectedCount);
      _selectedPileIndex = null;
      _selectedCount = 0;
    });

    if (_logic.winner == null) {
      setState(() {
        _isBotThinking = true;
      });

      await Future.delayed(const Duration(milliseconds: 1000));

      if (mounted) {
        setState(() {
          _logic.makeBotMove();
          _isBotThinking = false;
        });
      }
    }
  }

  void _resetGame() {
    setState(() {
      _logic.reset();
      _selectedPileIndex = null;
      _selectedCount = 0;
      _isBotThinking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    String status;
    if (_logic.winner != null) {
      status = _logic.winner == 1 ? "You Won! 🏆" : "Bot Won! 🤖";
    } else {
      status = _isBotThinking ? "Bot is thinking..." : "Your Turn";
    }

    return GameLayoutWrapper(
      title: 'Nim Game',
      onReset: _resetGame,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildStatusHeader(status),
              const SizedBox(height: 50),
              _buildPilesArea(),
              const SizedBox(height: 50),
              if (_logic.winner == null && !_isBotThinking) _buildControls(),
              if (_logic.winner != null) _buildPlayAgainButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusHeader(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Text(
        status,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
      ),
    );
  }

  Widget _buildPilesArea() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(_logic.piles.length, (index) {
        return _buildPile(index);
      }),
    );
  }

  Widget _buildPile(int index) {
    int count = _logic.piles[index];
    bool isSelectedPile = _selectedPileIndex == index;

    return GestureDetector(
      onTap: () {
        if (_isBotThinking || _logic.winner != null) return;
        setState(() {
          if (_selectedPileIndex == index) {
            _selectedPileIndex = null;
            _selectedCount = 0;
          } else {
            _selectedPileIndex = index;
            _selectedCount = 1;
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelectedPile 
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1) 
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelectedPile 
                ? Theme.of(context).colorScheme.primary 
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Text(
              "Pile ${String.fromCharCode(65 + index)}",
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white70),
            ),
            const SizedBox(height: 16),
            ...List.generate(count, (i) {
              bool isSelectedTile = isSelectedPile && i < _selectedCount;
              return GestureDetector(
                onTap: () {
                  if (_isBotThinking || _logic.winner != null) return;
                  setState(() {
                    _selectedPileIndex = index;
                    _selectedCount = i + 1;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  width: 60,
                  height: 12,
                  decoration: BoxDecoration(
                    color: isSelectedTile 
                        ? Theme.of(context).colorScheme.primary 
                        : const Color(0xFF6C63FF).withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: isSelectedTile ? [
                      BoxShadow(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                        blurRadius: 8,
                      )
                    ] : [],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Column(
      children: [
        if (_selectedPileIndex != null) ...[
          Text(
            "Removing $_selectedCount from Pile ${String.fromCharCode(65 + _selectedPileIndex!)}",
            style: const TextStyle(fontSize: 18, color: Colors.white),
          ),
          const SizedBox(height: 20),
        ],
        ElevatedButton(
          onPressed: _selectedPileIndex != null ? _handleRemove : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          child: const Text("Remove Items", style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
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
