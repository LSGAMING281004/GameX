import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import 'simon_says_logic.dart';

class SimonSaysScreen extends StatefulWidget {
  const SimonSaysScreen({super.key});

  @override
  State<SimonSaysScreen> createState() => _SimonSaysScreenState();
}

class _SimonSaysScreenState extends State<SimonSaysScreen> {
  final SimonSaysLogic _logic = SimonSaysLogic();
  SimonColor? _activeColor;
  bool _canTap = false;

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  void _startGame() {
    _logic.initGame();
    _playSequence();
  }

  Future<void> _playSequence() async {
    setState(() {
      _canTap = false;
      _logic.isPlayingSequence = true;
    });

    await Future.delayed(const Duration(milliseconds: 1000));

    for (var color in _logic.sequence) {
      if (!mounted) return;
      setState(() {
        _activeColor = color;
      });
      await Future.delayed(const Duration(milliseconds: 600));
      setState(() {
        _activeColor = null;
      });
      await Future.delayed(const Duration(milliseconds: 200));
    }

    if (mounted) {
      setState(() {
        _canTap = true;
        _logic.isPlayingSequence = false;
      });
    }
  }

  void _handleTap(SimonColor color) {
    if (!_canTap || _logic.isGameOver) {
      return;
    }

    // Visual feedback for tap
    setState(() {
      _activeColor = color;
    });
    
    // Mini delay for tap feedback
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        setState(() {
          _activeColor = null;
        });
      }
    });

    bool roundComplete = _logic.handleUserInput(color);

    if (_logic.isGameOver) {
      setState(() {
        _canTap = false;
      });
    } else if (roundComplete) {
      _playSequence();
    }
  }

  void _resetGame() {
    _startGame();
  }

  @override
  Widget build(BuildContext context) {
    return GameLayoutWrapper(
      title: 'Simon Says',
      onReset: _resetGame,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildScoreBoard(),
            const SizedBox(height: 50),
            _buildSimonGrid(),
            const SizedBox(height: 50),
            if (_logic.isGameOver) _buildGameOverMessage(),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreBoard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          const Text("SCORE", style: TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 2)),
          Text(
            _logic.score.toString(),
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildSimonGrid() {
    return SizedBox(
      width: 300,
      height: 300,
      child: Stack(
        children: [
          Positioned.fill(
            child: GridView.count(
              crossAxisCount: 2,
              padding: const EdgeInsets.all(10),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildSimonButton(SimonColor.green, Colors.green, Colors.greenAccent),
                _buildSimonButton(SimonColor.red, Colors.red, Colors.redAccent),
                _buildSimonButton(SimonColor.yellow, Colors.yellow, Colors.yellowAccent),
                _buildSimonButton(SimonColor.blue, Colors.blue, Colors.blueAccent),
              ],
            ),
          ),
          Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2C),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white10, width: 4),
              ),
              child: Icon(
                _logic.isPlayingSequence ? Icons.visibility : Icons.touch_app,
                color: Colors.white24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimonButton(SimonColor color, Color baseColor, Color activeColor) {
    bool isActive = _activeColor == color;

    return GestureDetector(
      onTapDown: (_) => _handleTap(color),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        decoration: BoxDecoration(
          color: isActive ? activeColor : baseColor.withValues(alpha: 0.6),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(color == SimonColor.green ? 140 : 10),
            topRight: Radius.circular(color == SimonColor.red ? 140 : 10),
            bottomLeft: Radius.circular(color == SimonColor.yellow ? 140 : 10),
            bottomRight: Radius.circular(color == SimonColor.blue ? 140 : 10),
          ),
          boxShadow: isActive ? [
            BoxShadow(color: activeColor.withValues(alpha: 0.6), blurRadius: 20, spreadRadius: 5)
          ] : [],
          border: Border.all(color: Colors.black26, width: 2),
        ),
      ),
    );
  }

  Widget _buildGameOverMessage() {
    return Column(
      children: [
        const Text(
          "Game Over!",
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.redAccent),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: _resetGame,
          icon: const Icon(Icons.refresh),
          label: const Text("Try Again"),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
        ),
      ],
    );
  }
}
