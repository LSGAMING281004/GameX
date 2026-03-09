import 'dart:math';

enum Choice { rock, paper, scissors, none }

enum GameResult { win, loss, draw, none }

class RockPaperScissorsLogic {
  Choice userChoice = Choice.none;
  Choice botChoice = Choice.none;
  GameResult result = GameResult.none;

  void play(Choice choice) {
    userChoice = choice;
    botChoice = _generateBotChoice();
    result = _calculateResult(userChoice, botChoice);
  }

  Choice _generateBotChoice() {
    final choices = [Choice.rock, Choice.paper, Choice.scissors];
    return choices[Random().nextInt(choices.length)];
  }

  GameResult _calculateResult(Choice user, Choice bot) {
    if (user == bot) return GameResult.draw;

    if ((user == Choice.rock && bot == Choice.scissors) ||
        (user == Choice.paper && bot == Choice.rock) ||
        (user == Choice.scissors && bot == Choice.paper)) {
      return GameResult.win;
    }

    return GameResult.loss;
  }

  void reset() {
    userChoice = Choice.none;
    botChoice = Choice.none;
    result = GameResult.none;
  }
}
