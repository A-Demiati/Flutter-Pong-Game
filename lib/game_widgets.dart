import 'package:flutter/material.dart';

class Ball extends StatelessWidget {
  final double x;
  final double y;

  const Ball({super.key, required this.x, required this.y});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment(x, y),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.red,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
                color: Colors.redAccent,
                blurRadius: 15,
                spreadRadius: 2
            )
          ],
        ),
        width: 15,
        height: 15,
      ),
    );
  }
}


class GameStik extends StatelessWidget {
  final double x;
  final double y;
  final double stikWidth; // This MUST match 'userWidth' from your logic
  final bool isVerticalMode;

  const GameStik({
    super.key,
    required this.x,
    required this.y,
    required this.stikWidth,
    required this.isVerticalMode,
  });

  @override
  Widget build(BuildContext context) {
    Size screenSize = MediaQuery.of(context).size;

    double calculatedSize = isVerticalMode
        ? (stikWidth / 2) * screenSize.width
        : (stikWidth / 2) * screenSize.height;

    return Container(
      alignment: isVerticalMode
          ? Alignment(((2 * x + stikWidth) / (2 - stikWidth)), y)
          : Alignment(x, ((2 * y + stikWidth) / (2 - stikWidth))),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Container(
          decoration: BoxDecoration(
            color: isVerticalMode ? Colors.blueAccent : Colors.white,
            boxShadow: [
              BoxShadow(
                color: isVerticalMode ? Colors.blue.withOpacity(0.4) : Colors.white24,
                blurRadius: 8,
              )
            ],
          ),

          width: isVerticalMode ? calculatedSize : 10,
          height: isVerticalMode ? 10 : calculatedSize,
        ),
      ),
    );
  }
}

class GameOverlay extends StatelessWidget {
  final bool statsGame;
  final String title;
  final int currentScore;
  final int topScore;
  final int pTotal;
  final int cTotal;

  const GameOverlay({
    super.key,
    required this.statsGame,
    required this.title,
    required this.currentScore,
    required this.topScore,
    required this.pTotal,
    required this.cTotal,
  });

  @override
  Widget build(BuildContext context) {
    if (statsGame) {
      return Container(
        alignment: const Alignment(0, 0.7),
        child: Text(
          '$currentScore',
          style: TextStyle(
            color: Colors.white.withOpacity(0.08),
            fontSize: 100,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }
    return Stack(
      children: [
        Container(
          alignment: const Alignment(0, -0.2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                  title,
                  style: const TextStyle(
                      color: Colors.blueAccent,
                      fontSize: 14,
                      letterSpacing: 4,
                      fontWeight: FontWeight.bold
                  )
              ),
              const SizedBox(height: 15),
              const Text(
                  'T A P   T O   P L A Y',
                  style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w300)
              ),
              const SizedBox(height: 10),
              Text(
                  'BEST SESSION: $topScore',
                  style: TextStyle(color: Colors.grey[700], fontSize: 14)
              ),
            ],
          ),
        ),

        Positioned(
          top: 60,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildScoreColumn("Computer", cTotal),
              _buildScoreColumn("YOU", pTotal),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildScoreColumn(String label, int score) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white24, fontSize: 12, letterSpacing: 2)),
        Text('$score', style: const TextStyle(color: Colors.white24, fontSize: 45, fontWeight: FontWeight.w200)),
      ],
    );
  }
}