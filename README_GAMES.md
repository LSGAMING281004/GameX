# Adding a New Game

The Offline Game Hub is designed to be fully modular! Follow these simple steps to add any new game (e.g., Sudoku, Chess).

## 1. Create the Game Folder
Under `lib/games/`, create a new folder for your game, e.g., `lib/games/sudoku/`. Keep all logic and UI files specific to that game inside this folder.

## 2. Use the Shared `GameLayoutWrapper`
In your main game screen widget, wrap your layout with `GameLayoutWrapper` from `lib/core/widgets/game_layout_wrapper.dart`. This ensures you get a unified App Bar, reset button, and consistent styling across all games.

```dart
return GameLayoutWrapper(
  title: 'Sudoku',
  onReset: _resetGame,
  child: ... // Your game UI
);
```

## 3. Support `GameMode` (Optional)
Your game screen should take `GameMode` as a constructor parameter if it supports playing against a Bot vs playing against a Friend locally.

```dart
class SudokuScreen extends StatefulWidget {
  final GameMode mode;
  const SudokuScreen({super.key, required this.mode});
  // ...
}
```

## 4. Register the Game
Finally, go to `lib/core/config/game_registry.dart` and add your game to the `availableGames` list.

```dart
GameMeta(
  id: 'sudoku',
  title: 'Sudoku',
  description: 'Number-placement puzzle.',
  icon: Icons.grid_on,
  route: '/game/sudoku',
  supportedModes: [GameMode.playWithBot], // Specify what it supports
),
```

## 5. Add Routing
In `lib/main.dart`, add a new case to the `onGenerateRoute` switch statement mapping to your new route.

```dart
case '/game/sudoku':
  final GameMode mode = settings.arguments as GameMode? ?? GameMode.playWithBot;
  builder = (BuildContext _) => SudokuScreen(mode: mode);
  break;
```

That's it! Your game will instantly appear on the Home Screen and be fully playable.
