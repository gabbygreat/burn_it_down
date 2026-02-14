import 'package:flutter/cupertino.dart';

class BurnButton extends StatefulWidget {
  final Future<void> Function()? onPressed;

  const BurnButton({super.key, this.onPressed});

  @override
  State<BurnButton> createState() => _BurnButtonState();
}

class _BurnButtonState extends State<BurnButton> {
  bool _isRunning = false;

  Future<void> _handleTap() async {
    if (_isRunning || widget.onPressed == null) {
      return;
    }

    setState(() {
      _isRunning = true;
    });

    try {
      await widget.onPressed!.call();
    } finally {
      if (mounted) {
        setState(() {
          _isRunning = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: CupertinoButton.filled(
          onPressed: (_isRunning || widget.onPressed == null)
              ? null
              : _handleTap,
          color: const Color.fromARGB(255, 240, 249, 252),
          foregroundColor: const Color.fromARGB(255, 63, 146, 223),
          borderRadius: BorderRadius.circular(100),
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
          child: Text(_isRunning ? 'Burning...' : 'Burn it'),
        ),
      ),
    );
  }
}
