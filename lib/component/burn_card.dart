import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

class BurnCardController {
  _BurnCardState? _state;

  void _attach(_BurnCardState state) {
    _state = state;
  }

  void _detach(_BurnCardState state) {
    if (_state == state) {
      _state = null;
    }
  }

  Future<void> burn() {
    return _state?._runBurnAnimation() ?? Future.value();
  }
}

class BurnCard extends StatefulWidget {
  final String text;
  final BurnCardController? controller;

  const BurnCard({super.key, required this.text, this.controller});

  @override
  State<BurnCard> createState() => _BurnCardState();
}

class _BurnCardState extends State<BurnCard>
    with SingleTickerProviderStateMixin {
  static const double _cardWidth = 400 * 1.7;
  static const double _cardHeight = 400 * 1.7;
  static const double _cardRadius = 32;

  late final AnimationController _burnController;

  @override
  void initState() {
    super.initState();
    _burnController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );
    widget.controller?._attach(this);
  }

  @override
  void didUpdateWidget(covariant BurnCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._detach(this);
      widget.controller?._attach(this);
    }
  }

  @override
  void dispose() {
    widget.controller?._detach(this);
    _burnController.dispose();
    super.dispose();
  }

  Future<void> _runBurnAnimation() async {
    if (_burnController.isAnimating) {
      await _burnController.forward();
      return;
    }

    await _burnController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _burnController,
      builder: (context, _) {
        final value = _burnController.value;
        final scale =
            lerpDouble(1.0, 0.94, Curves.easeOut.transform(value)) ?? 1.0;
        final rotation =
            lerpDouble(0.0, -0.02, Curves.easeInOut.transform(value)) ?? 0.0;
        final lift =
            lerpDouble(0.0, -16.0, Curves.easeOut.transform(value)) ?? 0.0;
        final fadeOut = value < 0.88
            ? 1.0
            : (lerpDouble(1.0, 0.0, (value - 0.88) / 0.12) ?? 1.0).clamp(
                0.0,
                1.0,
              );

        return Transform.translate(
          offset: Offset(0, lift),
          child: Transform.rotate(
            angle: rotation,
            child: Transform.scale(
              scale: scale,
              child: Opacity(
                opacity: fadeOut,
                child: Container(
                  width: _cardWidth,
                  height: _cardHeight,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 40,
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: _BurnShadowPainter(
                              progress: value,
                              radius: _cardRadius,
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(_cardRadius),
                          child: ClipPath(
                            clipper: _BurnClipper(progress: value),
                            child: Container(
                              color: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 60,
                              ),
                              child: Text(
                                widget.text,
                                style: const TextStyle(
                                  fontSize: 34,
                                  fontWeight: FontWeight.bold,
                                  height: 1.1,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: _PaperWarpPainter(
                              progress: value,
                              radius: _cardRadius,
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: _BurnAshPainter(
                              progress: value,
                              radius: _cardRadius,
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: _BurnEdgePainter(
                              progress: value,
                              radius: _cardRadius,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BurnClipper extends CustomClipper<Path> {
  final double progress;

  _BurnClipper({required this.progress});

  @override
  Path getClip(Size size) {
    final path = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final remove = _burnedRegionPath(size, progress, overscan: 0);
    return Path.combine(PathOperation.difference, path, remove);
  }

  @override
  bool shouldReclip(covariant _BurnClipper oldClipper) {
    return oldClipper.progress != progress;
  }
}

class _BurnShadowPainter extends CustomPainter {
  final double progress;
  final double radius;

  _BurnShadowPainter({required this.progress, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final visiblePath = _visibleCardPath(size, progress, radius);
    canvas.drawShadow(
      visiblePath,
      Colors.black.withValues(alpha: 0.20 * (1 - progress * 0.45)),
      15,
      false,
    );
  }

  @override
  bool shouldRepaint(covariant _BurnShadowPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.radius != radius;
  }
}

class _BurnEdgePainter extends CustomPainter {
  final double progress;
  final double radius;

  _BurnEdgePainter({required this.progress, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) {
      return;
    }

    final burn = Curves.easeInOutCubic.transform(progress);
    final edge = _burnEdgePath(size, progress, overscan: 5);
    final clipRect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );

    canvas.save();
    canvas.clipRRect(clipRect);

    final sootPaint = Paint()
      ..color = Colors.black.withValues(
        alpha: (0.04 + burn * 0.10).clamp(0.0, 0.14),
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawPath(edge.shift(const Offset(0, -8)), sootPaint);

    final charPaint = Paint()
      ..color = const Color.fromARGB(
        255,
        184,
        100,
        37,
      ).withValues(alpha: (0.2 + burn * 0.6).clamp(0.0, 0.75))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);

    final emberOuter = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color.fromARGB(0, 225, 154, 55),
          Color.fromARGB(255, 255, 141, 42),
          Color.fromARGB(0, 236, 207, 150),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 10
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final emberInner = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color.fromARGB(128, 255, 136, 0),
          Color.fromARGB(255, 253, 177, 2),
          Color.fromARGB(255, 255, 255, 210),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;

    canvas.drawPath(edge.shift(const Offset(0, -2)), charPaint);
    canvas.drawPath(edge, emberOuter);
    canvas.drawPath(edge, emberInner);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BurnEdgePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.radius != radius;
  }
}

class _PaperWarpPainter extends CustomPainter {
  final double progress;
  final double radius;

  _PaperWarpPainter({required this.progress, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) {
      return;
    }

    final burn = Curves.easeInOutCubic.transform(progress);
    final edgePoints = _burnEdgePoints(size, progress, overscan: 6);
    final clipRect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );

    canvas.save();
    canvas.clipRRect(clipRect);

    final curlDepth = 16 + burn * 14;
    final wobblePhase = burn * 24;
    final upperBandPoints = <Offset>[];
    final lowerBandPoints = <Offset>[];

    for (final point in edgePoints) {
      final local =
          math.sin((point.dx / size.width) * math.pi * 8.6 + wobblePhase) * 3.4;
      upperBandPoints.add(Offset(point.dx, point.dy - (curlDepth + local)));
      lowerBandPoints.add(Offset(point.dx, point.dy - (0.4 - local * 0.3)));
    }

    final warpBand = Path()
      ..addPath(_pathFromPoints(lowerBandPoints), Offset.zero)
      ..lineTo(upperBandPoints.last.dx, upperBandPoints.last.dy);
    for (var i = upperBandPoints.length - 1; i >= 0; i--) {
      warpBand.lineTo(upperBandPoints[i].dx, upperBandPoints[i].dy);
    }
    warpBand.close();

    final compressionShadow = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.black.withValues(alpha: 0.0),
          Colors.black.withValues(alpha: (0.06 + burn * 0.14).clamp(0.0, 0.23)),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.5);
    canvas.drawPath(warpBand, compressionShadow);

    final ridgeHighlight = Paint()
      ..color = Colors.white.withValues(
        alpha: (0.14 + burn * 0.24).clamp(0.0, 0.34),
      )
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4.5
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.2);
    canvas.drawPath(_pathFromPoints(upperBandPoints), ridgeHighlight);

    final ridgeShadow = Paint()
      ..color = Colors.black.withValues(
        alpha: (0.08 + burn * 0.2).clamp(0.0, 0.28),
      )
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 6
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5);
    canvas.drawPath(_pathFromPoints(lowerBandPoints), ridgeShadow);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PaperWarpPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.radius != radius;
  }
}

class _BurnAshPainter extends CustomPainter {
  final double progress;
  final double radius;

  _BurnAshPainter({required this.progress, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) {
      return;
    }

    final burn = Curves.easeInOutCubic.transform(progress).clamp(0.0, 1.0);
    final clipRect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );

    canvas.save();
    canvas.clipRRect(clipRect);

    const particleCount = 40;
    for (var i = 0; i < particleCount; i++) {
      final xSeed = _hash01(i * 17.37 + 4.2);
      final lifeSeed = _hash01(i * 11.13 + 9.1);
      final driftSeed = _hash01(i * 27.41 + 2.8);
      final sizeSeed = _hash01(i * 7.91 + 1.6);

      final x = xSeed * size.width;
      final birth = lifeSeed * 0.72;
      final age = (burn - birth) / 0.95;
      if (age <= 0 || age >= 1.18) {
        continue;
      }

      final edgeY = _burnYAtX(size, burn, x);
      final gravity = 170 + driftSeed * 132;
      final fallY = edgeY + 12 + (age * age * gravity) + (age * 50);
      final driftX = math.sin(age * 9.5 + i * 0.9) * (1.2 + driftSeed * 3.8);
      final shardSize = (1.2 + sizeSeed * 2.2) * (1 - age * 0.25);
      final fade = (1 - age / 1.18).clamp(0.0, 1.0);
      final center = Offset(x + driftX, fallY);
      final shardPath = _ashShardPath(center, shardSize, i, age, sizeSeed);

      final ashPaint = Paint()
        ..color = Color.lerp(
          const Color.fromARGB(255, 74, 59, 47),
          const Color.fromARGB(255, 149, 130, 116),
          sizeSeed,
        )!.withValues(alpha: (0.18 + sizeSeed * 0.28) * fade * fade);
      canvas.drawPath(shardPath, ashPaint);

      if (sizeSeed > 0.78 && age < 0.55) {
        final emberPaint = Paint()
          ..color = const Color.fromARGB(
            255,
            255,
            164,
            55,
          ).withValues(alpha: (0.08 + (1 - sizeSeed) * 0.22) * (1 - age / 0.55))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4);
        canvas.drawCircle(
          Offset(center.dx + driftX * 0.12, center.dy - 1),
          shardSize * 0.45,
          emberPaint,
        );
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BurnAshPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.radius != radius;
  }
}

Path _ashShardPath(
  Offset center,
  double size,
  int index,
  double age,
  double seed,
) {
  final sideCount = 4 + (seed * 4).floor();
  final rotation = seed * math.pi * 2 + age * 3.6;
  final path = Path();

  for (var j = 0; j < sideCount; j++) {
    final t = j / sideCount;
    final angle = rotation + t * math.pi * 2;
    final jitter = 0.52 + _hash01(index * 19.7 + j * 2.17) * 0.78;
    final radiusX = size * jitter;
    final radiusY = size * (0.65 + jitter * 0.35);
    final point = Offset(
      center.dx + math.cos(angle) * radiusX,
      center.dy + math.sin(angle) * radiusY,
    );

    if (j == 0) {
      path.moveTo(point.dx, point.dy);
    } else {
      path.lineTo(point.dx, point.dy);
    }
  }

  path.close();
  return path;
}

Path _burnEdgePath(Size size, double progress, {double overscan = 0}) {
  return _pathFromPoints(_burnEdgePoints(size, progress, overscan: overscan));
}

Path _pathFromPoints(List<Offset> points) {
  final path = Path();
  if (points.isEmpty) {
    return path;
  }

  path.moveTo(points.first.dx, points.first.dy);
  for (var i = 1; i < points.length; i++) {
    path.lineTo(points[i].dx, points[i].dy);
  }
  return path;
}

Path _burnedRegionPath(Size size, double progress, {double overscan = 0}) {
  final points = _burnEdgePoints(size, progress, overscan: overscan);
  if (points.isEmpty) {
    return Path();
  }

  final path = Path()
    ..moveTo(points.first.dx, size.height + 40)
    ..lineTo(points.last.dx, size.height + 40);

  for (var i = points.length - 1; i >= 0; i--) {
    path.lineTo(points[i].dx, points[i].dy);
  }

  path.close();
  return path;
}

Path _visibleCardPath(Size size, double progress, double radius) {
  final roundedRectPath = Path()
    ..addRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
    );
  final burnedRegion = _burnedRegionPath(size, progress, overscan: 0);
  return Path.combine(PathOperation.difference, roundedRectPath, burnedRegion);
}

List<Offset> _burnEdgePoints(
  Size size,
  double progress, {
  double overscan = 0,
}) {
  final width = size.width;
  final burn = Curves.easeInOutCubic.transform(progress).clamp(0.0, 1.0);
  final baseY = size.height + 28 - burn * (size.height + 100);

  final points = <Offset>[];
  final start = -overscan;
  final end = width + overscan;

  for (double x = start; x <= end; x += 3) {
    final normalX = (x / width).clamp(-0.4, 1.4);
    final waveA = math.sin(normalX * math.pi * 3.2 + burn * 11.5) * 14;
    final waveB = math.sin(normalX * math.pi * 11.4 - burn * 16.0) * 8.5;
    final waveC = math.sin(normalX * math.pi * 25.0 + burn * 38.0) * 4.2;
    final jagged = math.sin(normalX * math.pi * 42.0 - burn * 73.0) * 2.8;
    final spikeSeed = math.sin(normalX * math.pi * 8.6 + burn * 19.0);
    final spike = math.pow(math.max(0.0, spikeSeed), 3).toDouble() * 8.5;
    final y = (baseY + waveA + waveB + waveC + jagged - spike).clamp(
      -60.0,
      size.height + 40.0,
    );
    points.add(Offset(x, y));
  }

  return points;
}

double _burnYAtX(Size size, double burn, double x) {
  final normalX = (x / size.width).clamp(-0.4, 1.4);
  final baseY = size.height + 28 - burn * (size.height + 100);
  final waveA = math.sin(normalX * math.pi * 3.2 + burn * 11.5) * 14;
  final waveB = math.sin(normalX * math.pi * 11.4 - burn * 16.0) * 6.5;
  final waveC = math.sin(normalX * math.pi * 25.0 + burn * 38.0) * 3.2;
  final jagged = math.sin(normalX * math.pi * 42.0 - burn * 73.0) * 1.8;
  final spikeSeed = math.sin(normalX * math.pi * 8.6 + burn * 19.0);
  final spike = math.pow(math.max(0.0, spikeSeed), 3).toDouble() * 8.5;
  return (baseY + waveA + waveB + waveC + jagged - spike).clamp(
    -60.0,
    size.height + 40.0,
  );
}

double _hash01(double input) {
  final s = math.sin(input * 91.391 + 12.819) * 43758.5453;
  return s - s.floorToDouble();
}
