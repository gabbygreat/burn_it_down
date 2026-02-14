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
  late final math.Random _random;
  late _BurnProfile _burnProfile;

  @override
  void initState() {
    super.initState();
    _random = math.Random();
    _burnProfile = _BurnProfile.random(_random);
    _burnController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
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

    setState(() {
      _burnProfile = _BurnProfile.random(_random);
    });

    await _burnController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _burnController,
      builder: (context, _) {
        final value = _burnController.value;
        final scale =
            lerpDouble(1.0, 0.94, Curves.linear.transform(value)) ?? 1.0;
        final rotation =
            lerpDouble(0.0, -0.02, Curves.linear.transform(value)) ?? 0.0;
        final lift =
            lerpDouble(0.0, -16.0, Curves.linear.transform(value)) ?? 0.0;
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
                              profile: _burnProfile,
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(_cardRadius),
                          child: ClipPath(
                            clipper: _BurnClipper(
                              progress: value,
                              profile: _burnProfile,
                            ),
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
                              profile: _burnProfile,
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
                              profile: _burnProfile,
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
                              profile: _burnProfile,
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
  final _BurnProfile profile;

  _BurnClipper({required this.progress, required this.profile});

  @override
  Path getClip(Size size) {
    final path = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final remove = _burnedRegionPath(
      size,
      progress,
      overscan: 0,
      profile: profile,
    );
    return Path.combine(PathOperation.difference, path, remove);
  }

  @override
  bool shouldReclip(covariant _BurnClipper oldClipper) {
    return oldClipper.progress != progress || oldClipper.profile != profile;
  }
}

class _BurnShadowPainter extends CustomPainter {
  final double progress;
  final double radius;
  final _BurnProfile profile;

  _BurnShadowPainter({
    required this.progress,
    required this.radius,
    required this.profile,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final visiblePath = _visibleCardPath(
      size,
      progress,
      radius,
      profile: profile,
    );
    canvas.drawShadow(
      visiblePath,
      Colors.black.withValues(alpha: 0.20 * (1 - progress * 0.45)),
      15,
      false,
    );
  }

  @override
  bool shouldRepaint(covariant _BurnShadowPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.radius != radius ||
        oldDelegate.profile != profile;
  }
}

class _BurnEdgePainter extends CustomPainter {
  final double progress;
  final double radius;
  final _BurnProfile profile;

  _BurnEdgePainter({
    required this.progress,
    required this.radius,
    required this.profile,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) {
      return;
    }

    final burn = _burnProgress(progress);
    final edge = _burnEdgePath(
      size,
      progress,
      overscan: 5,
      profile: profile,
    );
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
    return oldDelegate.progress != progress ||
        oldDelegate.radius != radius ||
        oldDelegate.profile != profile;
  }
}

class _PaperWarpPainter extends CustomPainter {
  final double progress;
  final double radius;
  final _BurnProfile profile;

  _PaperWarpPainter({
    required this.progress,
    required this.radius,
    required this.profile,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) {
      return;
    }

    final burn = _burnProgress(progress);
    final edgePoints = _burnEdgePoints(
      size,
      progress,
      overscan: 6,
      profile: profile,
    );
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
    return oldDelegate.progress != progress ||
        oldDelegate.radius != radius ||
        oldDelegate.profile != profile;
  }
}

class _BurnAshPainter extends CustomPainter {
  final double progress;
  final double radius;
  final _BurnProfile profile;

  _BurnAshPainter({
    required this.progress,
    required this.radius,
    required this.profile,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) {
      return;
    }

    final burn = _burnProgress(progress);
    final clipRect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );

    canvas.save();
    canvas.clipRRect(clipRect);

    const particleCount = 40;
    for (var i = 0; i < particleCount; i++) {
      final xSeed = _hash01(i * 17.37 + 4.2 + profile.noiseOffset * 0.11);
      final lifeSeed = _hash01(i * 11.13 + 9.1 + profile.noiseOffset * 0.07);
      final driftSeed = _hash01(i * 27.41 + 2.8 + profile.noiseOffset * 0.19);
      final sizeSeed = _hash01(i * 7.91 + 1.6 + profile.noiseOffset * 0.13);

      final x = xSeed * size.width;
      final birth = lifeSeed * 0.72;
      final age = (burn - birth) / 0.95;
      if (age <= 0 || age >= 1.18) {
        continue;
      }

      final edgeY = _burnYAtX(size, burn, x, profile: profile);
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
    return oldDelegate.progress != progress ||
        oldDelegate.radius != radius ||
        oldDelegate.profile != profile;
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

class _BurnProfile {
  final double sideDirection;
  final double sideStrength;
  final double sideLeadPower;
  final double sideTrailPower;
  final double sideRampStart;
  final double depthRange;
  final double waveAFreq;
  final double waveASpeed;
  final double waveAAmp;
  final double waveBFreq;
  final double waveBSpeed;
  final double waveBAmp;
  final double waveCFreq;
  final double waveCSpeed;
  final double waveCAmp;
  final double jaggedFreq;
  final double jaggedSpeed;
  final double jaggedAmp;
  final double spikeFreq;
  final double spikeSpeed;
  final double spikeAmp;
  final double spikePower;
  final double travelFreq;
  final double travelSpeed;
  final double travelAmp;
  final double turbulenceFreq;
  final double turbulenceSpeed;
  final double turbulenceAmp;
  final double phase;
  final double noiseOffset;

  const _BurnProfile({
    required this.sideDirection,
    required this.sideStrength,
    required this.sideLeadPower,
    required this.sideTrailPower,
    required this.sideRampStart,
    required this.depthRange,
    required this.waveAFreq,
    required this.waveASpeed,
    required this.waveAAmp,
    required this.waveBFreq,
    required this.waveBSpeed,
    required this.waveBAmp,
    required this.waveCFreq,
    required this.waveCSpeed,
    required this.waveCAmp,
    required this.jaggedFreq,
    required this.jaggedSpeed,
    required this.jaggedAmp,
    required this.spikeFreq,
    required this.spikeSpeed,
    required this.spikeAmp,
    required this.spikePower,
    required this.travelFreq,
    required this.travelSpeed,
    required this.travelAmp,
    required this.turbulenceFreq,
    required this.turbulenceSpeed,
    required this.turbulenceAmp,
    required this.phase,
    required this.noiseOffset,
  });

  factory _BurnProfile.random(math.Random random) {
    return _BurnProfile(
      sideDirection: random.nextBool() ? 1 : -1,
      sideStrength: 0.12 + random.nextDouble() * 0.18,
      sideLeadPower: 1.08 + random.nextDouble() * 0.38,
      sideTrailPower: 1.35 + random.nextDouble() * 0.7,
      sideRampStart: 0.06 + random.nextDouble() * 0.1,
      depthRange: 96 + random.nextDouble() * 30,
      waveAFreq: 2.8 + random.nextDouble() * 0.8,
      waveASpeed: 10 + random.nextDouble() * 4,
      waveAAmp: 12 + random.nextDouble() * 6,
      waveBFreq: 10 + random.nextDouble() * 3,
      waveBSpeed: 14 + random.nextDouble() * 5,
      waveBAmp: 6 + random.nextDouble() * 5,
      waveCFreq: 21 + random.nextDouble() * 8,
      waveCSpeed: 30 + random.nextDouble() * 12,
      waveCAmp: 3 + random.nextDouble() * 3.8,
      jaggedFreq: 34 + random.nextDouble() * 14,
      jaggedSpeed: 55 + random.nextDouble() * 26,
      jaggedAmp: 1.8 + random.nextDouble() * 2.8,
      spikeFreq: 7.4 + random.nextDouble() * 3.4,
      spikeSpeed: 15 + random.nextDouble() * 8.2,
      spikeAmp: 6.5 + random.nextDouble() * 6.5,
      spikePower: 2.6 + random.nextDouble() * 1.2,
      travelFreq: 1.7 + random.nextDouble() * 1.1,
      travelSpeed: 1.0 + random.nextDouble() * 0.9,
      travelAmp: 0.016 + random.nextDouble() * 0.026,
      turbulenceFreq: 6.0 + random.nextDouble() * 3.2,
      turbulenceSpeed: 9 + random.nextDouble() * 5,
      turbulenceAmp: 0.01 + random.nextDouble() * 0.018,
      phase: random.nextDouble() * math.pi * 2,
      noiseOffset: random.nextDouble() * 1000,
    );
  }
}

Path _burnEdgePath(
  Size size,
  double progress, {
  double overscan = 0,
  required _BurnProfile profile,
}) {
  return _pathFromPoints(
    _burnEdgePoints(size, progress, overscan: overscan, profile: profile),
  );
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

Path _burnedRegionPath(
  Size size,
  double progress, {
  double overscan = 0,
  required _BurnProfile profile,
}) {
  final points = _burnEdgePoints(
    size,
    progress,
    overscan: overscan,
    profile: profile,
  );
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

Path _visibleCardPath(
  Size size,
  double progress,
  double radius, {
  required _BurnProfile profile,
}) {
  final roundedRectPath = Path()
    ..addRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
    );
  final burnedRegion = _burnedRegionPath(
    size,
    progress,
    overscan: 0,
    profile: profile,
  );
  return Path.combine(PathOperation.difference, roundedRectPath, burnedRegion);
}

List<Offset> _burnEdgePoints(
  Size size,
  double progress, {
  double overscan = 0,
  required _BurnProfile profile,
}) {
  final width = size.width;
  final burn = _burnProgress(progress);
  final points = <Offset>[];
  final start = -overscan;
  final end = width + overscan;

  if (burn <= 0) {
    for (double x = start; x <= end; x += 2) {
      points.add(Offset(x, size.height + 40));
    }
    return points;
  }

  for (double x = start; x <= end; x += 2) {
    final normalX = x / width;
    final y = _burnEdgeY(size.height, burn, normalX, profile);
    points.add(Offset(x, y));
  }

  return points;
}

double _burnYAtX(Size size, double burn, double x, {required _BurnProfile profile}) {
  return _burnEdgeY(size.height, burn, x / size.width, profile);
}

double _burnProgress(double progress) {
  return Curves.linear.transform(progress.clamp(0.0, 1.0));
}

double _localBurnAtX(double burn, double normalX, _BurnProfile profile) {
  if (burn <= 0) {
    return 0;
  }

  final x = normalX.clamp(0.0, 1.0);
  final favored = profile.sideDirection > 0 ? x : (1 - x);
  final trailing = 1 - favored;
  final ramp =
      ((burn - profile.sideRampStart) / (1 - profile.sideRampStart)).clamp(0.0, 1.0);
  final ramped = Curves.linear.transform(ramp);
  final sideAdvance =
      math.pow(favored, profile.sideLeadPower).toDouble() *
      profile.sideStrength *
      ramped;
  final sideLag =
      math.pow(trailing, profile.sideTrailPower).toDouble() *
      profile.sideStrength *
      0.62 *
      ramped;
  final travel =
      math.sin(
        x * math.pi * profile.travelFreq +
            profile.phase -
            burn * math.pi * profile.travelSpeed,
      ) *
      profile.travelAmp *
      (0.2 + ramped * 0.8);
  final turbulence =
      math.sin(
        x * math.pi * profile.turbulenceFreq +
            profile.phase * 0.37 +
            burn * profile.turbulenceSpeed,
      ) *
      profile.turbulenceAmp *
      burn;

  return (burn + sideAdvance - sideLag + travel + turbulence).clamp(0.0, 1.0);
}

double _burnEdgeY(
  double sizeHeight,
  double burn,
  double normalXRaw,
  _BurnProfile profile,
) {
  final normalX = normalXRaw.clamp(-0.4, 1.4);
  final localBurn = _localBurnAtX(burn, normalX, profile);
  final localBaseY = sizeHeight + 28 - localBurn * (sizeHeight + profile.depthRange);
  final waveA =
      math.sin(
        normalX * math.pi * profile.waveAFreq +
            localBurn * profile.waveASpeed +
            profile.phase,
      ) *
      profile.waveAAmp;
  final waveB =
      math.sin(
        normalX * math.pi * profile.waveBFreq -
            localBurn * profile.waveBSpeed +
            profile.phase * 0.5,
      ) *
      profile.waveBAmp;
  final waveC =
      math.sin(
        normalX * math.pi * profile.waveCFreq +
            localBurn * profile.waveCSpeed +
            profile.phase * 1.4,
      ) *
      profile.waveCAmp;
  final jagged =
      math.sin(
        normalX * math.pi * profile.jaggedFreq -
            localBurn * profile.jaggedSpeed +
            profile.phase * 0.7,
      ) *
      profile.jaggedAmp;
  final spikeSeed =
      math.sin(
        normalX * math.pi * profile.spikeFreq +
            localBurn * profile.spikeSpeed +
            profile.phase * 1.8,
      );
  final spike =
      math.pow(math.max(0.0, spikeSeed), profile.spikePower).toDouble() *
      profile.spikeAmp;
  final spikeSeed2 =
      math.sin(
        normalX * math.pi * (profile.spikeFreq * 1.9) -
            localBurn * (profile.spikeSpeed * 1.35) +
            profile.phase * 0.9,
      );
  final spike2 =
      math.pow(math.max(0.0, spikeSeed2), profile.spikePower + 1.4).toDouble() *
      (profile.spikeAmp * 0.55);

  return (localBaseY + waveA + waveB + waveC + jagged - spike - spike2).clamp(
    -60.0,
    sizeHeight + 40.0,
  );
}

double _hash01(double input) {
  final s = math.sin(input * 91.391 + 12.819) * 43758.5453;
  return s - s.floorToDouble();
}
