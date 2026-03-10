import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/widgets/game_layout_wrapper.dart';
import 'not_a_robot_logic.dart';

class NotARobotScreen extends StatefulWidget {
  const NotARobotScreen({super.key});

  @override
  State<NotARobotScreen> createState() => _NotARobotScreenState();
}

class _NotARobotScreenState extends State<NotARobotScreen> with SingleTickerProviderStateMixin {
  final RobotGameLogic _logic = RobotGameLogic();
  final TextEditingController _textController = TextEditingController();
  
  // Timer for "Catch Checkbox"
  late AnimationController _animController;
  late Animation<double> _anim;
  
  // Checkbox position
  double _checkboxX = 0;
  double _checkboxY = 0;

  // Pre-computed random transforms for CAPTCHA text (refreshed when text changes)
  List<Offset> _charOffsets = [];
  List<double> _charRotations = [];
  List<double> _charAlphas = [];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat(reverse: true);
    _anim = Tween<double>(begin: -10, end: 10).animate(_animController);
    _startNewGame();
  }

  void _refreshCharRandoms(String text) {
    final random = Random();
    _charOffsets = List.generate(
      text.length,
      (_) => Offset(random.nextDouble() * 5 - 2.5, random.nextDouble() * 10 - 5),
    );
    _charRotations = List.generate(
      text.length,
      (_) => (random.nextDouble() * 40 - 20) * pi / 180,
    );
    _charAlphas = List.generate(
      text.length,
      (_) => 0.7 + random.nextDouble() * 0.3,
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _startNewGame() {
    setState(() {
      _logic.startNewGame();
      _textController.clear();
      _moveCheckbox();
      // Pre-compute randomness if the first challenge is a text challenge
      if (_logic.currentChallenge?.type == RobotChallengeType.typeText) {
        _refreshCharRandoms(_logic.currentTextChallenge.targetText);
      }
    });
  }

  void _completeCurrentAndRefresh() {
    setState(() {
      _logic.completeCurrentChallenge();
      if (!_logic.isGameOver && _logic.currentChallenge?.type == RobotChallengeType.typeText) {
        _refreshCharRandoms(_logic.currentTextChallenge.targetText);
      }
    });
  }

  void _moveCheckbox() {
    final random = Random();
    // Assuming a roughly 300x300 spawn area
    setState(() {
      _checkboxX = random.nextDouble() * 250 - 125;
      _checkboxY = random.nextDouble() * 250 - 125;
    });
  }

  void _showGameWonDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A3C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified_user, color: Colors.greenAccent),
            SizedBox(width: 10),
            Text('Human Verified', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          'You have proven you are not a robot.',
          style: TextStyle(color: Colors.white70, fontSize: 16),
          textAlign: TextAlign.center,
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

  Widget _buildImageChallenge() {
    final data = _logic.currentImageChallenge;
    
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Color(0xFF1E88E5), // Classic CAPTCHA blue
            borderRadius: BorderRadius.only(topLeft: Radius.circular(8), topRight: Radius.circular(8)),
          ),
          width: 320,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Select all squares with', style: TextStyle(color: Colors.white, fontSize: 16)),
              Text(
                data.target,
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        Container(
          width: 320,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(8), bottomRight: Radius.circular(8)),
            border: Border.all(color: Colors.grey.shade300, width: 2),
          ),
          child: Column(
            children: [
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                ),
                itemCount: 9,
                itemBuilder: (context, index) {
                  bool isSelected = data.selectedIndices.contains(index);
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                         if (isSelected) {
                            data.selectedIndices.remove(index);
                         } else {
                            data.selectedIndices.add(index);
                         }
                      });
                    },
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(
                          color: Colors.grey.shade200,
                          child: Icon(data.icons[index], size: 40, color: Colors.blueGrey),
                        ),
                        if (isSelected)
                          Container(
                            color: Colors.blue.withValues(alpha: 0.3),
                            padding: const EdgeInsets.all(4),
                            alignment: Alignment.topLeft,
                            child: const Icon(Icons.check_circle, color: Colors.blue, size: 24),
                          ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E88E5)),
                  onPressed: () {
                    Set<int> correct = data.correctIndices;
                    Set<int> selected = data.selectedIndices;
                    
                    if (correct.length == selected.length && correct.containsAll(selected)) {
                       _completeCurrentAndRefresh();
                       if (_logic.isGameWon) _showGameWonDialog();
                    } else {
                       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select all matching images.'), duration: Duration(seconds: 1)));
                       setState(() { _logic.startNewGame(); });
                    }
                  },
                  child: const Text('VERIFY', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextChallenge() {
    final data = _logic.currentTextChallenge;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 300,
          height: 100,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey),
          ),
          child: AnimatedBuilder(
            animation: _animController,
            builder: (context, child) {
              final chars = data.targetText.split('');
              return Transform.rotate(
                angle: _anim.value * pi / 180, // slight wobble
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(chars.length, (i) {
                    final offset = i < _charOffsets.length ? _charOffsets[i] : Offset.zero;
                    final rotation = i < _charRotations.length ? _charRotations[i] : 0.0;
                    final alpha = i < _charAlphas.length ? _charAlphas[i] : 0.9;
                    return Transform.translate(
                      offset: offset,
                      child: Transform.rotate(
                        angle: rotation,
                        child: Text(
                          chars[i],
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 4,
                            color: Colors.black.withValues(alpha: alpha),
                            decoration: TextDecoration.lineThrough,
                            decorationStyle: TextDecorationStyle.wavy,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: 300,
          child: TextField(
            controller: _textController,
            style: const TextStyle(color: Colors.white, fontSize: 24, letterSpacing: 4),
            textAlign: TextAlign.center,
            decoration: const InputDecoration(
              hintText: 'Type the text',
              hintStyle: TextStyle(color: Colors.grey, letterSpacing: 0),
              filled: true,
              fillColor: Color(0xFF2A2A3C),
              border: OutlineInputBorder(),
            ),
            onSubmitted: (value) {
               if (data.check(value)) {
                  _textController.clear();
                  _completeCurrentAndRefresh();
                  if (_logic.isGameWon) _showGameWonDialog();
               } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Incorrect. Try again!'), duration: Duration(seconds: 1)));
                  _startNewGame();
               }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCatchCheckboxChallenge() {
    return Center(
      child: Container(
        width: 300,
        height: 300,
        decoration: BoxDecoration(
          color: const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300, width: 2),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Positioned(
              top: 20,
              child: Text("Check the box to proceed", style: TextStyle(fontSize: 18, color: Colors.black87, fontWeight: FontWeight.bold)),
            ),
            AnimatedPositioned(
               duration: const Duration(milliseconds: 200),
               curve: Curves.fastOutSlowIn,
               left: 150 + _checkboxX - 25, // center is 150, minus half width
               top: 150 + _checkboxY - 25, 
               child: GestureDetector(
                 onTapDown: (_) {
                    // It ran away!
                    _moveCheckbox();
                 },
                 onDoubleTap: () {
                    // Have to double tap quickly to catch it or get lucky
                    _completeCurrentAndRefresh();
                    if (_logic.isGameWon) _showGameWonDialog();
                 },
                 child: Container(
                   width: 50,
                   height: 50,
                   decoration: BoxDecoration(
                     color: Colors.white,
                     border: Border.all(color: Colors.grey),
                     borderRadius: BorderRadius.circular(4),
                   ),
                 ),
               ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentChallenge() {
    if (_logic.isGameOver) return const SizedBox.shrink();

    final type = _logic.currentChallenge?.type;
    switch (type) {
      case RobotChallengeType.selectImages:
        return _buildImageChallenge();
      case RobotChallengeType.typeText:
        return _buildTextChallenge();
      case RobotChallengeType.catchCheckbox:
        return _buildCatchCheckboxChallenge();
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameLayoutWrapper(
      title: 'Not a Robot',
      onReset: _startNewGame,
      child: Center(
        child: _buildCurrentChallenge(),
      ),
    );
  }
}
