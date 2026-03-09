import 'package:flutter/material.dart';
import '../models/game_meta.dart';

class GameRegistry {
  static const List<GameMeta> availableGames = [
    GameMeta(
      id: 'tictactoe',
      title: 'Tic-Tac-Toe',
      description: 'Classic 3x3 grid game.',
      icon: Icons.grid_3x3,
      route: '/game/tictactoe',
      supportedModes: [GameMode.playWithFriend, GameMode.playWithBot],
    ),
    GameMeta(
      id: 'memory',
      title: 'Memory Match',
      description: 'Flip and match pairs of cards.',
      icon: Icons.style,
      route: '/game/memory',
      supportedModes: [GameMode.playWithFriend], // Single player mode technically
    ),
    GameMeta(
      id: 'snake',
      title: 'Snake Game',
      description: 'Classic arcade snake game.',
      icon: Icons.fiber_manual_record, // Corrected icon name
      route: '/game/snake',
      supportedModes: [GameMode.playWithBot], // Single player
    ),
    GameMeta(
      id: 'hangman',
      title: 'Hangman',
      description: 'Guess the hidden word.',
      icon: Icons.person_search,
      route: '/game/hangman',
      supportedModes: [GameMode.playWithBot], // Single player
    ),
    GameMeta(
      id: 'number_guessing',
      title: 'Number Guessing',
      description: 'Guess the secret number.',
      icon: Icons.numbers,
      route: '/game/number_guessing',
      supportedModes: [GameMode.playWithBot], // Single player
    ),
    GameMeta(
      id: 'connect_four',
      title: 'Connect Four',
      description: 'Drop pieces to match four.',
      icon: Icons.grid_4x4,
      route: '/game/connect_four',
      supportedModes: [GameMode.playWithFriend], // Local multiplayer
    ),
    GameMeta(
      id: 'rock_paper_scissors',
      title: 'Rock Paper Scissors',
      description: 'Classic Rock Paper Scissors.',
      icon: Icons.front_hand,
      route: '/game/rock_paper_scissors',
      supportedModes: [GameMode.playWithBot],
    ),
    GameMeta(
      id: 'nim',
      title: 'Nim Game',
      description: 'Strategy game with piles.',
      icon: Icons.horizontal_rule,
      route: '/game/nim',
      supportedModes: [GameMode.playWithBot],
    ),
    GameMeta(
      id: 'puzzle15',
      title: '15 Puzzle',
      description: 'Slide tiles to arrange numbers.',
      icon: Icons.grid_4x4,
      route: '/game/puzzle15',
      supportedModes: [GameMode.playWithBot],
    ),
    GameMeta(
      id: 'lights_out',
      title: 'Lights Out',
      description: 'Turn off all the lights.',
      icon: Icons.lightbulb,
      route: '/game/lights_out',
      supportedModes: [GameMode.playWithBot],
    ),
    GameMeta(
      id: 'bulls_and_cows',
      title: 'Bulls and Cows',
      description: 'Mastermind-style number game.',
      icon: Icons.numbers,
      route: '/game/bulls_and_cows',
      supportedModes: [GameMode.playWithBot],
    ),
    GameMeta(
      id: 'simon_says',
      title: 'Simon Says',
      description: 'Repeat the color sequence.',
      icon: Icons.gesture,
      route: '/game/simon_says',
      supportedModes: [GameMode.playWithBot],
    ),
    GameMeta(
      id: 'avoid_bomb',
      title: 'Avoid the Bomb',
      description: 'Find safe tiles, avoid bombs.',
      icon: Icons.dangerous,
      route: '/game/avoid_bomb',
      supportedModes: [GameMode.playWithBot],
    ),
    GameMeta(
      id: 'dots_and_boxes',
      title: 'Dots and Boxes',
      description: 'Capture squares by drawing lines.',
      icon: Icons.apps,
      route: '/game/dots_and_boxes',
      supportedModes: [GameMode.playWithBot],
    ),
    GameMeta(
      id: 'game2048',
      title: '2048',
      description: 'Merge tiles to reach 2048.',
      icon: Icons.grid_view,
      route: '/game/game2048',
      supportedModes: [GameMode.playWithBot],
    ),
    GameMeta(
      id: 'zip',
      title: 'Zip',
      description: 'Connect numbers & cover the grid.',
      icon: Icons.gesture,
      route: '/game/zip',
      supportedModes: [GameMode.playWithBot],
    ),
    GameMeta(
      id: 'mini_sudoku',
      title: 'Mini Sudoku',
      description: '6x6 Logic-based number puzzle.',
      icon: Icons.grid_4x4,
      route: '/game/mini_sudoku',
      supportedModes: [GameMode.playWithBot],
    ),
    GameMeta(
      id: 'queens',
      title: 'Queens',
      description: 'Constraint-based logic puzzle.',
      icon: Icons.workspace_premium,
      route: '/game/queens',
      supportedModes: [GameMode.playWithBot],
    ),
    GameMeta(
      id: 'tango',
      title: 'Tango',
      description: 'Sun & Moon balance grid puzzle.',
      icon: Icons.brightness_6,
      route: '/game/tango',
      supportedModes: [GameMode.playWithBot],
    ),
  ];

  static GameMeta? getGameById(String id) {
    try {
      return availableGames.firstWhere((game) => game.id == id);
    } catch (_) {
      return null;
    }
  }
}
