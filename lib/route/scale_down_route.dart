import 'dart:ui';

import 'package:demo/component/burn_button.dart';
import 'package:flutter/material.dart';

class ScaleDownRoute extends PageRouteBuilder {
  final Widget child;
  final Future<void> Function()? onBurnPressed;

  ScaleDownRoute({required this.child, this.onBurnPressed})
    : super(
        transitionDuration: const Duration(milliseconds: 900),
        reverseTransitionDuration: const Duration(milliseconds: 900),
        pageBuilder: (_, __, ___) => child,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );

          return AnimatedBuilder(
            animation: curved,
            builder: (context, _) {
              final scale = lerpDouble(1.0, 0.65, curved.value) ?? 1.0;
              final borderRadius = lerpDouble(0.0, 32.0, curved.value) ?? 0.0;

              return Scaffold(
                backgroundColor: Colors.white,
                body: Opacity(
                  opacity: curved.value,
                  child: SafeArea(
                    child: Column(
                      children: [
                        Expanded(
                          child: Stack(
                            children: [
                              Center(
                                child: Transform.scale(
                                  scale: scale,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                      borderRadius,
                                    ),
                                    child: child,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        BurnButton(
                          onPressed: () async {
                            await onBurnPressed?.call();
                            if (context.mounted) {
                              Navigator.of(context).pop();
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
}
