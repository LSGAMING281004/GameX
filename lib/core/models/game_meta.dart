import 'package:flutter/material.dart';

enum GameMode {
  playWithFriend,
  playWithBot,
}

class GameMeta {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final String route;
  final List<GameMode> supportedModes;

  const GameMeta({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.route,
    this.supportedModes = const [GameMode.playWithFriend, GameMode.playWithBot],
  });
}
