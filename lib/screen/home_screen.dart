import 'package:demo/route/scale_up_route.dart';
import 'package:demo/screen/thought_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: Align(
        alignment: Alignment.bottomCenter,
        child: CupertinoButton(
          onPressed: () =>
              Navigator.of(context).push(ScaleUpRoute(child: ThoughtScreen())),
          padding: EdgeInsets.only(bottom: 30),
          foregroundColor: Color.fromARGB(255, 63, 146, 223),
          child: Text('Write a thought'),
        ),
      ),
    );
  }
}
