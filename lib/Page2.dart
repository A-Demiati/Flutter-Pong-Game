import 'package:flutter/material.dart';
import 'MyDrawer.dart';
import 'Page1.dart';
class pageNumber2 extends StatelessWidget {
  const pageNumber2({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: Colors.grey[900],
      appBar: AppBar(),
      body: Center(

        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,

          children: [

            Text("Thank you for playing the game",style: TextStyle(color: Colors.yellow[700]),),
            Text("Top Score: $topScore",style: TextStyle(color: Colors.yellow[700],fontSize: 50),),

          ],
        ),
      ),
      drawer: myDrawer(),
    );
  }
}
