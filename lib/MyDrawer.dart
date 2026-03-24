import 'package:flutter/material.dart';
import 'Page1.dart';
import 'Page2.dart';
import 'package:game_in_flutter/Vertical.dart';
class myDrawer extends StatelessWidget {
  const myDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(

          child:  ListView(
            // padding: EdgeInsets.zero,
            children: [

              DrawerHeader(child: Text('Drawer'),
                decoration: BoxDecoration(
                  color: Colors.blue,
                ),),

              ListTile(
                title: Text('Horizontal'),
                onTap: (){
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => pageNumber1()));

                },
              ),
              ListTile(
                title: Text('Vertical'),
                onTap: (){
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => VerticalScreen()));

                },
              ),
              ListTile(
                title: Text('Top Score'),
                onTap: (){
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => pageNumber2()));
                },
              )
            ],
          ),

    );
  }
}
