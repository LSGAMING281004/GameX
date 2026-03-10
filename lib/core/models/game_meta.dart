import 'package:flutter/material.dart';

enum GameMode {
  playWithFriend,
  playWithBot,
}

enum GameDifficulty {
  easy,
  medium,
  hard,
}

class GameMeta {
  final String id;
  final String title;
  final String description;
  final String rules;
  final IconData icon;
  final String route;
  final List<GameMode> supportedModes;
  final bool supportsDifficulty;

  const GameMeta({
    required this.id,
    required this.title,
    required this.description,
    this.rules = '',
    required this.icon,
    required this.route,
    this.supportedModes = const [GameMode.playWithFriend, GameMode.playWithBot],
    this.supportsDifficulty = false,
  });
}

/// Arguments passed to game routes
class GameRouteArgs {
  final GameMode mode;
  final GameDifficulty difficulty;

  const GameRouteArgs({
    this.mode = GameMode.playWithBot,
    this.difficulty = GameDifficulty.medium,
  });
}
