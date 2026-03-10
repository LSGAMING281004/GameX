import 'dart:math';
import 'package:flutter/material.dart';

enum RobotChallengeType {
  selectImages,
  typeText,
  catchCheckbox,
}

class RobotChallenge {
  final RobotChallengeType type;
  bool isCompleted = false;

  RobotChallenge(this.type);
}

// 1. Image Challenge Data
class ImageChallengeData {
  final String target;
  final List<IconData> icons;
  final Set<int> correctIndices;
  final Set<int> selectedIndices = {};

  ImageChallengeData(this.target, this.icons, this.correctIndices);

  factory ImageChallengeData.generate() {
    final random = Random();
    const categories = {
      'Traffic Lights': [Icons.traffic, Icons.emoji_transportation, Icons.car_crash, Icons.local_taxi],
      'Bicycles': [Icons.pedal_bike, Icons.directions_bike, Icons.electric_bike, Icons.motorcycle],
      'Crosswalks': [Icons.transfer_within_a_station, Icons.nordic_walking, Icons.directions_walk, Icons.hail],
    };

    final targetCategory = categories.keys.elementAt(random.nextInt(categories.length));
    final correctIconsPool = categories[targetCategory]!;
    
    // Gather all other icons for decoys
    List<IconData> decoys = [];
    categories.forEach((key, value) {
      if (key != targetCategory) decoys.addAll(value);
    });

    List<IconData> finalIcons = [];
    Set<int> correctIndices = {};

    // Pick 3-4 correct ones
    int numCorrect = 3 + random.nextInt(2);
    for (int i = 0; i < 9; i++) {
       if (i < numCorrect) {
          finalIcons.add(correctIconsPool[random.nextInt(correctIconsPool.length)]);
       } else {
          finalIcons.add(decoys[random.nextInt(decoys.length)]);
       }
    }

    finalIcons.shuffle(random);
    for (int i = 0; i < 9; i++) {
       if (correctIconsPool.contains(finalIcons[i])) {
          correctIndices.add(i);
       }
    }

    return ImageChallengeData(targetCategory, finalIcons, correctIndices);
  }

  bool check() {
    return selectedIndices.length == correctIndices.length && 
           selectedIndices.containsAll(correctIndices);
  }
}

// 2. Text Challenge Data
class TextChallengeData {
  final String targetText;
  
  TextChallengeData(this.targetText);

  factory TextChallengeData.generate() {
    final chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // Avoid ambiguous chars 1, I, O, 0
    final random = Random();
    String result = '';
    for (int i = 0; i < 6; i++) {
       result += chars[random.nextInt(chars.length)];
    }
    return TextChallengeData(result);
  }

  bool check(String input) {
    return input.toUpperCase() == targetText;
  }
}

class RobotGameLogic {
  List<RobotChallenge> challenges = [];
  int currentChallengeIndex = 0;
  bool isGameOver = false;
  bool isGameWon = false;
  
  // Expose the current data
  late ImageChallengeData currentImageChallenge;
  late TextChallengeData currentTextChallenge;

  void startNewGame() {
    challenges = [
      RobotChallenge(RobotChallengeType.selectImages),
      RobotChallenge(RobotChallengeType.typeText),
      RobotChallenge(RobotChallengeType.catchCheckbox),
    ];
    // Shuffle the order of challenges
    challenges.shuffle();
    
    currentChallengeIndex = 0;
    isGameOver = false;
    isGameWon = false;
    
    _generateCurrentChallengeData();
  }

  void _generateCurrentChallengeData() {
    if (currentChallengeIndex >= challenges.length) return;
    
    final type = challenges[currentChallengeIndex].type;
    if (type == RobotChallengeType.selectImages) {
      currentImageChallenge = ImageChallengeData.generate();
    } else if (type == RobotChallengeType.typeText) {
      currentTextChallenge = TextChallengeData.generate();
    }
  }

  void completeCurrentChallenge() {
    if (isGameOver) return;

    challenges[currentChallengeIndex].isCompleted = true;
    currentChallengeIndex++;

    if (currentChallengeIndex >= challenges.length) {
      isGameWon = true;
      isGameOver = true;
    } else {
      _generateCurrentChallengeData();
    }
  }

  RobotChallenge? get currentChallenge => 
    currentChallengeIndex < challenges.length ? challenges[currentChallengeIndex] : null;
}
