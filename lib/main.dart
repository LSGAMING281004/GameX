import 'package:flutter/material.dart';
import 'screens/home/home_screen.dart';
import 'games/tictactoe/tictactoe_screen.dart';
import 'games/memory/memory_screen.dart';
import 'games/snake/snake_screen.dart';
import 'games/hangman/hangman_screen.dart';
import 'games/number_guessing/number_guessing_screen.dart';
import 'games/connect_four/connect_four_screen.dart';
import 'games/rock_paper_scissors/rock_paper_scissors_screen.dart';
import 'games/nim/nim_screen.dart';
import 'games/puzzle15/puzzle15_screen.dart';
import 'games/lights_out/lights_out_screen.dart';
import 'games/bulls_and_cows/bulls_and_cows_screen.dart';
import 'games/simon_says/simon_says_screen.dart';
import 'games/avoid_bomb/avoid_bomb_screen.dart';
import 'games/dots_and_boxes/dots_and_boxes_screen.dart';
import 'games/game2048/game2048_screen.dart';

import 'games/mini_sudoku/mini_sudoku_screen.dart';
import 'games/queens/queens_screen.dart';
import 'games/tango/tango_screen.dart';
import 'games/minesweeper/minesweeper_screen.dart';
import 'games/crossword/crossword_screen.dart';
import 'games/wordle/wordle_screen.dart';
import 'games/password/password_screen.dart';
import 'games/not_a_robot/not_a_robot_screen.dart';
import 'games/word_search/word_search_screen.dart';
import 'core/models/game_meta.dart';

void main() {
  runApp(const MultiGameApp());
}

class MultiGameApp extends StatelessWidget {
  const MultiGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GameX',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF), // A modern vibrant purple
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF1E1E2C), // Deep premium background
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        cardTheme: CardTheme(
          color: const Color(0xFF2A2A3C),
          elevation: 8,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        textTheme: const TextTheme(
            headlineMedium: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
            titleLarge: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
            bodyMedium: TextStyle(color: Colors.white70),
        ),
      ),
      initialRoute: '/',
      onGenerateRoute: (settings) {
        WidgetBuilder builder;
        final args = settings.arguments;
        
        // Extract GameRouteArgs if available
        GameRouteArgs routeArgs;
        if (args is GameRouteArgs) {
          routeArgs = args;
        } else if (args is GameMode) {
          routeArgs = GameRouteArgs(mode: args);
        } else {
          routeArgs = const GameRouteArgs();
        }
        
        switch (settings.name) {
          case '/':
            builder = (BuildContext _) => const HomeScreen();
            break;
          case '/game/tictactoe':
            builder = (BuildContext _) => TicTacToeScreen(mode: routeArgs.mode);
            break;
          case '/game/memory':
            builder = (BuildContext _) => const MemoryGameScreen();
            break;
          case '/game/snake':
            builder = (BuildContext _) => const SnakeGameScreen();
            break;
          case '/game/hangman':
            builder = (BuildContext _) => const HangmanScreen();
            break;
          case '/game/number_guessing':
            builder = (BuildContext _) => const NumberGuessingScreen();
            break;
          case '/game/rock_paper_scissors':
            builder = (BuildContext _) => const RockPaperScissorsScreen();
            break;
          case '/game/nim':
            builder = (BuildContext _) => const NimScreen();
            break;
          case '/game/puzzle15':
            builder = (BuildContext _) => const Puzzle15Screen();
            break;
          case '/game/lights_out':
            builder = (BuildContext _) => const LightsOutScreen();
            break;
          case '/game/bulls_and_cows':
            builder = (BuildContext _) => const BullsAndCowsScreen();
            break;
          case '/game/simon_says':
            builder = (BuildContext _) => const SimonSaysScreen();
            break;
          case '/game/avoid_bomb':
            builder = (BuildContext _) => const AvoidBombScreen();
            break;
          case '/game/dots_and_boxes':
            builder = (BuildContext _) => const DotsAndBoxesScreen();
            break;
          case '/game/game2048':
            builder = (BuildContext _) => const Game2048Screen();
            break;
          case '/game/connect_four':
            builder = (BuildContext _) => const ConnectFourScreen();
            break;
          case '/game/wordle':
            builder = (BuildContext _) => const WordleScreen();
            break;
          case '/game/password':
            builder = (BuildContext _) => const PasswordScreen();
            break;
          case '/game/not_a_robot':
            builder = (BuildContext _) => const NotARobotScreen();
            break;
          case '/game/word_search':
            builder = (BuildContext _) => const WordSearchScreen();
            break;
          // Games with difficulty support
          case '/game/tango':
            builder = (BuildContext _) => TangoScreen(difficulty: routeArgs.difficulty);
            break;
          case '/game/queens':
            builder = (BuildContext _) => QueensScreen(difficulty: routeArgs.difficulty);
            break;

          case '/game/mini_sudoku':
            builder = (BuildContext _) => MiniSudokuScreen(difficulty: routeArgs.difficulty);
            break;
          case '/game/minesweeper':
            builder = (BuildContext _) => MinesweeperScreen(difficulty: routeArgs.difficulty);
            break;
          case '/game/crossword':
            builder = (BuildContext _) => CrosswordScreen(difficulty: routeArgs.difficulty);
            break;
          default:
            builder = (BuildContext _) => const Scaffold(
              body: Center(child: Text('Game not found!')),
            );
        }
        return MaterialPageRoute(builder: builder, settings: settings);
      },
    );
  }
}
