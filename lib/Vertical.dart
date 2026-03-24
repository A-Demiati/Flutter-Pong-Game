import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'game_widgets.dart';
import 'game_logic.dart';
import 'main.dart';

int vTopScore = 0;
int vPlayerScore = 0;
int vComputerScore = 0;

class VerticalScreen extends StatefulWidget {
  const VerticalScreen({super.key});

  @override
  State<VerticalScreen> createState() => _VerticalScreenState();
}

class _VerticalScreenState extends State<VerticalScreen> with GameLogic {
  double stickX = 0;      // Player (Bottom)
  double topStickX = 0;   // Computer (Top)
  double userWidth = 0.5; // Logic width (Matches visual blue bar)

  double vX = 0;
  double vY = 0;

  void startGame() {
    if (statsGame) return;

    setState(() {
      // Calculate the initial "Serve" aimed at the computer's center
      var serve = calculateServeVelocity(
        isVerticalMode: true,
        targetPos: topStickX,
        paddleWidth: userWidth,
      );
      vX = serve["vx"]!;
      // Starting vertical speed (scaled by logic later)
      vY = -0.003;
    });

    baseStartGame(() => setState(() {}));

    gameTimer = Timer.periodic(const Duration(milliseconds: 1), (timer) {
      runGameLoop(
        isVerticalMode: true, // TRUE for Vertical Mode
        vx: vX,
        vy: vY,
        screenSize: MediaQuery.of(context).size, // <--- Passes Screen Dimensions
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
    // Player Paddle (Bottom)
    if (ballY >= 0.88 && ballY <= 0.95) {
      if (checkPaddleHit(ballX, stickX, userWidth) && vY > 0) {
        vY = -vY.abs(); // Bounce Up
        vX = getNewAngle(ballX, stickX, userWidth); // Apply hit angle
      }
    }

    if (ballY <= -0.88 && ballY >= -0.95) {
      if (checkPaddleHit(ballX, topStickX, userWidth) && vY < 0) {
        vY = vY.abs(); // Bounce Down
        vX = getNewAngle(ballX, topStickX, userWidth);
      }
    }
  }

  void _moveAI() {
    setState(() {
      double aiStep = getAiMovement(
        currentStikPos: topStickX,
        ballTarget: ballX,
        width: userWidth,
        currentSpeedFactor: gameSpeedFactor, // Passing it, but logic ignores it
        screenSize: MediaQuery.of(context).size,
        isVerticalMode: true,
      );
      topStickX = (topStickX + aiStep).clamp(-1.0, 1.0 - userWidth);
    });
  }

  void _checkWinLoss() {
    if (ballY >= 1.1) {
      vComputerScore++; // Ball went past player
      _endSession();
    } else if (ballY <= -1.1) {
      vPlayerScore++; // Ball went past computer
      _endSession();
    }
  }

  void _endSession() {
    baseStopGame((finalScore) {
      if (finalScore > vTopScore) vTopScore = finalScore;
    });
  }

  @override
  Widget build(BuildContext context) {
    return RawKeyboardListener(
      focusNode: FocusNode(),
      autofocus: true,
      onKey: (event) {
        if (event.isKeyPressed(LogicalKeyboardKey.arrowLeft)) {
          setState(() => stickX = (stickX - 0.1).clamp(-1.0, 1.0 - userWidth));
        } else if (event.isKeyPressed(LogicalKeyboardKey.arrowRight)) {
          setState(() => stickX = (stickX + 0.1).clamp(-1.0, 1.0 - userWidth));
        }
      },
      child: GestureDetector(
        onTap: startGame,
        onHorizontalDragUpdate: (details) {
          setState(() {
            double delta = details.delta.dx / (MediaQuery.of(context).size.width / 2);
            stickX = (stickX + delta).clamp(-1.0, 1.0 - userWidth);
          });
        },
        child: Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              GameOverlay(
                statsGame: statsGame,
                title: "V E R T I C A L   M O D E $globalDifficulty",
                currentScore: currentScore,
                topScore: vTopScore,
                pTotal: vPlayerScore,
                cTotal: vComputerScore,
              ),

              GameStik(
                x: topStickX,
                y: -0.9,
                stikWidth: userWidth,
                isVerticalMode: true,
              ),

              GameStik(
                x: stickX,
                y: 0.9,
                stikWidth: userWidth,
                isVerticalMode: true,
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