import 'package:demo/component/burn_card.dart';
import 'package:flutter/material.dart';

class BurnScreen extends StatelessWidget {
  const BurnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(child: BurnCard(text: 'text')),
            ),
          ],
        ),
      ),
    );
  }
}
