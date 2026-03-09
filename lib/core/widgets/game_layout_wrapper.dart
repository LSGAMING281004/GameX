import 'package:flutter/material.dart';

class GameLayoutWrapper extends StatelessWidget {
  final String title;
  final Widget child;
  final VoidCallback? onReset;
  final List<Widget>? actions;

  const GameLayoutWrapper({
    super.key,
    required this.title,
    required this.child,
    this.onReset,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          title, 
          style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (onReset != null)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Reset Game',
                onPressed: onReset,
              ),
            ),
          ...?actions,
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).scaffoldBackgroundColor,
              const Color(0xFF14141E), // Slightly darker shade for depth
            ],
          ),
        ),
        child: SafeArea(
          child: child,
        ),
      ),
    );
  }
}
