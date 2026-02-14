import 'package:flutter/cupertino.dart';

class BurnButton extends StatelessWidget {
  const BurnButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: CupertinoButton.filled(
          onPressed: () => Navigator.of(context).pop(),
          color: const Color.fromARGB(255, 240, 249, 252),
          foregroundColor: Color.fromARGB(255, 63, 146, 223),
          borderRadius: BorderRadius.circular(100),
          padding: EdgeInsets.symmetric(horizontal: 30, vertical: 10),
          child: Text('Burn it'),
        ),
      ),
    );
  }
}
