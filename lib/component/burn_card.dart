import 'package:flutter/material.dart';

class BurnCard extends StatelessWidget {
  final String text;
  const BurnCard({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 400 * 1.7,
      width: 250 * 1.7,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 60),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }
}
