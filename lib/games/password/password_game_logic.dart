class PasswordRule {
  final int id;
  final String text;
  final bool Function(String) validator;

  const PasswordRule({
    required this.id,
    required this.text,
    required this.validator,
  });
}

class PasswordGameLogic {
  static final List<PasswordRule> allRules = [
    PasswordRule(
      id: 1,
      text: 'Rule 1: Your password must be at least 5 characters.',
      validator: (p) => p.length >= 5,
    ),
    PasswordRule(
      id: 2,
      text: 'Rule 2: Your password must include a number.',
      validator: (p) => p.contains(RegExp(r'[0-9]')),
    ),
    PasswordRule(
      id: 3,
      text: 'Rule 3: Your password must include an uppercase letter.',
      validator: (p) => p.contains(RegExp(r'[A-Z]')),
    ),
    PasswordRule(
      id: 4,
      text: 'Rule 4: Your password must include a special character.',
      validator: (p) => p.contains(RegExp(r'[!@#\$%\^&\*\(\)_\+\-=\[\]\{\};:"\\|,.<>/?]')),
    ),
    PasswordRule(
      id: 5,
      text: 'Rule 5: The digits in your password must add up to 25.',
      validator: (p) {
        int sum = 0;
        for (int i = 0; i < p.length; i++) {
          final int? digit = int.tryParse(p[i]);
          if (digit != null) sum += digit;
        }
        return sum == 25;
      },
    ),
    PasswordRule(
      id: 6,
      text: 'Rule 6: Your password must include a month of the year.',
      validator: (p) {
        final lowerP = p.toLowerCase();
        const months = ['january', 'february', 'march', 'april', 'may', 'june', 'july', 'august', 'september', 'october', 'november', 'december'];
        return months.any((month) => lowerP.contains(month));
      },
    ),
    PasswordRule(
      id: 7,
      text: 'Rule 7: Your password must include a Roman numeral (I, V, X, L, C, D, M).',
      validator: (p) => p.contains(RegExp(r'[IVXLCDM]')),
    ),
    PasswordRule(
      id: 8,
      text: 'Rule 8: Your password must contain the name of a GameX game (e.g., zip, tango).',
      validator: (p) {
        final lowerP = p.toLowerCase();
        const games = ['tictactoe', 'memory', 'snake', 'hangman', 'connect', 'rock', 'nim', 'puzzle', 'lights', 'bulls', 'simon', 'avoid', 'dots', '2048', 'tango', 'queens', 'zip', 'sudoku', 'minesweeper', 'crossword', 'wordle'];
        return games.any((game) => lowerP.contains(game));
      },
    ),
  ];

  String currentPassword = '';
  // The highest rule index we have currently revealed to the player.
  int maxRevealedRuleIndex = 0;

  bool get isGameWon {
    if (maxRevealedRuleIndex < allRules.length - 1) return false;
    return checkAllRevealedRules();
  }

  void updatePassword(String text) {
    currentPassword = text;
    _updateRevealedRules();
  }

  void _updateRevealedRules() {
    // If the player satisfies the latest revealed rule, reveal the next one.
    if (maxRevealedRuleIndex < allRules.length - 1) {
       // Check if all *currently revealed* rules are satisfied
       if (checkAllRevealedRules()) {
          maxRevealedRuleIndex++;
       }
    }
  }

  bool checkAllRevealedRules() {
    for (int i = 0; i <= maxRevealedRuleIndex; i++) {
      if (!allRules[i].validator(currentPassword)) {
        return false;
      }
    }
    return true;
  }
}
