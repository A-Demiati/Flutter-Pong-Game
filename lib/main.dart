import 'package:flutter/material.dart';
import 'Page1.dart';
import 'Vertical.dart';
// 0.4 = Easy, 0.6 = Medium, 0.8 = Hard, 1.0 = Impossible
double globalDifficulty = 0.85;

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const AppMainScreen(),
    );
  }
}

class AppMainScreen extends StatefulWidget {
  const AppMainScreen({super.key});

  @override
  State<AppMainScreen> createState() => _AppMainScreenState();
}

class _AppMainScreenState extends State<AppMainScreen> {

  String get difficultyLabel {
    if (globalDifficulty <= 0.4) return "EASY";
    if (globalDifficulty <= 0.65) return "MEDIUM";
    if (globalDifficulty < 1.0) return "HARD";
    return "IMPOSSIBLE";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text('PONG GME'),
        centerTitle: true,
        backgroundColor: Colors.blueGrey[900],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'SELECT DIFFICULTY',
              style: TextStyle(color: Colors.white70, fontSize: 14, letterSpacing: 2),
            ),
            const SizedBox(height: 10),

            // --- DIFFICULTY SLIDER ---
            Text(
              difficultyLabel,
              style: TextStyle(
                color: globalDifficulty >= 1.0 ? Colors.red : Colors.greenAccent,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(
              width: 300,
              child: Slider(
                value: globalDifficulty,
                min: 0.4,
                max: 1.0,
                divisions: 3,
                activeColor: Colors.greenAccent,
                onChanged: (double value) {
                  setState(() {
                    globalDifficulty = value;
                  });
                },
              ),
            ),

            const SizedBox(height: 50),

            _gameButton(
                context,
                label: "CLASSIC (HORIZONTAL)",
                color: Colors.blue,
                target: const pageNumber1()
            ),

            const SizedBox(height: 20),

            _gameButton(
                context,
                label: "Phone (VERTICAL)",
                color: Colors.purpleAccent,
                target: const VerticalScreen()
            ),

            const SizedBox(height: 60),
            const Text(
              'Created By AHMAD DEMIATI',
              style: TextStyle(color: Colors.yellow, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _gameButton(BuildContext context, {required String label, required Color color, required Widget target}) {
    return SizedBox(
      width: 250,
      height: 60,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => target));
        },
        child: Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}