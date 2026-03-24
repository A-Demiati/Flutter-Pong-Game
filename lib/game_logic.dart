import 'dart:async';
import 'package:flutter/material.dart';
import 'main.dart';

mixin GameLogic {
  bool statsGame = false;
  double ballX = 0;
  double ballY = 0;
  int currentScore = 0;
  double gameSpeedFactor = 1.0;

  // Physics Constants
  double speedIncrement = 0.000065; // Growth per millisecond
  double maxSpeed = 5.0;            // Balanced cap for playability

  Timer? gameTimer;
  Timer? scoreTimer;

  void baseStartGame(Function onUpdateUI) {
    statsGame = true;
    currentScore = 0;
    ballX = 0; // Reset to center
    ballY = 0; // Reset to center
    gameSpeedFactor = 1.0; // Reset acceleration

    scoreTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      currentScore++;
      onUpdateUI();
    });
  }

  void baseStopGame(Function(int finalScore) onStop) {
    gameTimer?.cancel();
    scoreTimer?.cancel();
    statsGame = false;
    onStop(currentScore);
  }

  Map<String, double> calculateServeVelocity({
    required bool isVerticalMode,
    required double targetPos,
    required double paddleWidth,
  }) {
    double targetCenter = targetPos + (paddleWidth / 2);

    if (isVerticalMode) {
      return {
        "vx": (targetCenter * 0.005),
        "vy": -0.005 // Starts moving UP
      };
    } else {
      return {
        "vx": -0.005, // Starts moving LEFT
        "vy": (targetCenter * 0.005)
      };
    }
  }
  void runGameLoop({
    required bool isVerticalMode,
    required double vx,
    required double vy,
    required Size screenSize, // Essential for resolution independence
    required Function(double newVx, double newVy) onCollision,
    required Function onTick,
  }) {
    if (gameSpeedFactor < maxSpeed) {
      gameSpeedFactor += speedIncrement;
    }

    double referenceDimension = isVerticalMode ? screenSize.height : screenSize.width;
    double timeScaling = referenceDimension / 1000;

    ballX += vx * gameSpeedFactor * timeScaling;
    ballY += vy * gameSpeedFactor * timeScaling;

    if (isVerticalMode) {
      if (ballX >= 1 || ballX <= -1) onCollision(-vx, vy);
    } else {
      if (ballY >= 1 || ballY <= -1) onCollision(vx, -vy);
    }

    onTick();
  }

  bool checkPaddleHit(double ballPos, double paddlePos, double width) {
    return (ballPos >= paddlePos && ballPos <= (paddlePos + width));
  }

  double getNewAngle(double ballPos, double paddlePos, double width) {
    double paddleMid = paddlePos + (width / 2);
    double hitRelative = (ballPos - paddleMid) / (width / 2);

    return hitRelative * 0.004;
  }

  /// --- PRO-TIER AI LOGIC ---
  /// --- DYNAMIC AI SPEED LOGIC ---
  double getAiMovement({
    required double currentStikPos,
    required double ballTarget,
    required double width,
    required double currentSpeedFactor,
    required Size screenSize,
    required bool isVerticalMode,
  }) {
    double paddleMid = currentStikPos + (width / 2);

    // 1. Calculate screen scaling
    double referenceDimension = isVerticalMode ? screenSize.height : screenSize.width;
    double timeScaling = referenceDimension / 1000;

    double finalAiSpeed;

    // 2. THE CONDITIONAL LOGIC:
    if (globalDifficulty >= 1.0) {
      // If Difficulty is 1.0, AI moves at the ball's ABSOLUTE MAX speed
      // (Base 0.005 * Max 3.0 = 0.015)
      finalAiSpeed = 0.005 * maxSpeed;
    } else {
      // Otherwise, the AI moves at a raw speed equal to the globalDifficulty
      // Note: We multiply by 0.01 to keep the units manageable
      // (e.g., 0.8 difficulty = 0.008 speed)
      finalAiSpeed = globalDifficulty * 0.01;
    }

    // 3. Apply the time scaling so it feels the same on all screens
    double constantAISpeed = finalAiSpeed * timeScaling;

    // 4. Execute movement
    if ((paddleMid - ballTarget).abs() > 0.02) {
      return (paddleMid < ballTarget) ? constantAISpeed : -constantAISpeed;
    }
    return 0;
  }
}