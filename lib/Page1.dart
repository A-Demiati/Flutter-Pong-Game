import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'game_widgets.dart';
import 'game_logic.dart';
import 'main.dart';

int topScore = 0;
int playerScore = 0;
int computerScore = 0;

class pageNumber1 extends StatefulWidget {
  const pageNumber1({super.key});

  @override
  State<pageNumber1> createState() => _pageNumber1State();
}

class _pageNumber1State extends State<pageNumber1> with GameLogic {
  double stickY = 0;      // Player (Right)
  double leftStikY = 0;   // Computer (Left)
  double userWidth = 0.5;

  // Current Velocity
  double vX = 0;
  double vY = 0;

  /// --- 1. START GAME ---
  void startGame() {
    if (statsGame) return;

    setState(() {
      var serve = calculateServeVelocity(
        isVerticalMode: false,
        targetPos: leftStikY,
        paddleWidth: userWidth,
      );
      vX = serve["vx"]!;
      vY = serve["vy"]!;
    });

    baseStartGame(() => setState(() {}));

    gameTimer = Timer.periodic(const Duration(milliseconds: 1), (timer) {
      runGameLoop(
        isVerticalMode: false, // or false for horizontal
        vx: vX,
        vy: vY,
        screenSize: MediaQuery.of(context).size, // <--- Add this line
        onCollision: (newVx, newVy) {
          vX = newVx;
          vY = newVy;
        },
        onTick: () {
          setState(() {
            _checkPaddleCollisions();
            _moveAI();
            _checkWinLoss();
          });
        },
      );
    });
  }

  void _checkPaddleCollisions() {
    if (ballX >= 0.88 && ballX <= 0.95) {
      if (checkPaddleHit(ballY, stickY, userWidth) && vX > 0) {
        vX = -vX.abs(); // Bounce Left
        vY = getNewAngle(ballY, stickY, userWidth); // Apply hit angle
      }
    }

    if (ballX <= -0.88 && ballX >= -0.95) {
      if (checkPaddleHit(ballY, leftStikY, userWidth) && vX < 0) {
        vX = vX.abs(); // Bounce Right
        vY = getNewAngle(ballY, leftStikY, userWidth);
      }
    }
  }

  void _moveAI() {
    setState(() {
      double aiStep = getAiMovement(
        currentStikPos: leftStikY,
        ballTarget: ballY,
        width: userWidth,
        currentSpeedFactor: gameSpeedFactor,
        screenSize: MediaQuery.of(context).size,
        isVerticalMode: false,
      );
      leftStikY = (leftStikY + aiStep).clamp(-1.0, 1.0 - userWidth);
    });
  }

  void _checkWinLoss() {
    if (ballX >= 1.1) {
      computerScore++; // Ball went past player (Right)
      _endSession();
    } else if (ballX <= -1.1) {
      playerScore++; // Ball went past computer (Left)
      _endSession();
    }
  }

  void _endSession() {
    baseStopGame((finalScore) {
      if (finalScore > topScore) topScore = finalScore;
    });
  }

  @override
  Widget build(BuildContext context) {
    return RawKeyboardListener(
      focusNode: FocusNode(),
      autofocus: true,
      onKey: (event) {
        if (event.isKeyPressed(LogicalKeyboardKey.arrowUp)) {
          setState(() => stickY = (stickY - 0.1).clamp(-1.0, 1.0 - userWidth));
        } else if (event.isKeyPressed(LogicalKeyboardKey.arrowDown)) {
          setState(() => stickY = (stickY + 0.1).clamp(-1.0, 1.0 - userWidth));
        }
      },
      child: GestureDetector(
        onTap: startGame,
        onVerticalDragUpdate: (details) {
          setState(() {
            double delta = details.delta.dy / (MediaQuery.of(context).size.height / 2);
            stickY = (stickY + delta).clamp(-1.0, 1.0 - userWidth);
          });
        },
        child: Scaffold(
          backgroundColor: Colors.grey[900],
          body: Stack(
            children: [
              GameOverlay(
                statsGame: statsGame,
                title: "C L A S S I C   M O D E $globalDifficulty",
                currentScore: currentScore,
                topScore: topScore,
                pTotal: playerScore,
                cTotal: computerScore,
              ),

              GameStik(
                x: -0.9,
                y: leftStikY,
                stikWidth: userWidth,
                isVerticalMode: false,
              ),

              GameStik(
                x: 0.9,
                y: stickY,
                stikWidth: userWidth,
                isVerticalMode: false,
              ),

              // THE BALL
              Ball(x: ballX, y: ballY),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    scoreTimer?.cancel();
    super.dispose();
  }
}