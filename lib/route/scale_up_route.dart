import 'dart:ui';

import 'package:flutter/material.dart';

class ScaleUpRoute extends PageRouteBuilder {
  final Widget child;
  ScaleUpRoute({required this.child})
    : super(
        transitionDuration: const Duration(milliseconds: 800),
        reverseTransitionDuration: const Duration(milliseconds: 800),
        pageBuilder: (_, __, ___) => child,
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );

          return AnimatedBuilder(
            animation: curved,
            builder: (context, _) {
              final scale = lerpDouble(0.1, 1.0, curved.value) ?? 0.1;
              final opacity = lerpDouble(0.0, 1.0, curved.value) ?? 0.0;
              final borderRadius =
                  lerpDouble(100.0, 0.0, curved.value) ?? 100.0;

              return Stack(
                children: [
                  Opacity(
                    opacity: curved.value * 0.5,
                    child: Container(color: Colors.black12),
                  ),

                  Center(
                    child: Opacity(
                      opacity: opacity,
                      child: Transform.scale(
                        scale: scale,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(borderRadius),
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      );
}
