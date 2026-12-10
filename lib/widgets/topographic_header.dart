import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class _TerrainHill {
  const _TerrainHill({
    required this.cx,
    required this.cy,
    required this.rx,
    required this.ry,
    required this.amp,
    required this.angle,
  });

  final double cx;
  final double cy;
  final double rx;
  final double ry;
  final double amp;
  final double angle;

  double sample(double u, double v) {
    final du = u - cx;
    final dv = v - cy;
    final cosA = math.cos(angle);
    final sinA = math.sin(angle);
    final ru = (du * cosA - dv * sinA) / rx;
    final rv = (du * sinA + dv * cosA) / ry;
    final d2 = ru * ru + rv * rv;
    if (d2 > 6.5) return 0.0;
    return amp * math.exp(-d2);
  }
}

/// Paints the deep charcoal background with smooth, non-intersecting organic
/// topographic contour lines computed from an isotropic 2D elevation field.
class TopographicBackgroundPainter extends CustomPainter {
  const TopographicBackgroundPainter({this.lineOpacity = 0.08});

  final double lineOpacity;

  static const List<_TerrainHill> _hills = [
    _TerrainHill(cx: 0.04, cy: 0.14, rx: 0.34, ry: 0.24, amp: 1.15, angle: 0.42),
    _TerrainHill(cx: 0.78, cy: 0.12, rx: 0.30, ry: 0.22, amp: 1.05, angle: -0.35),
    _TerrainHill(cx: 0.15, cy: 0.66, rx: 0.38, ry: 0.28, amp: 1.00, angle: 0.28),
    _TerrainHill(cx: 0.90, cy: 0.56, rx: 0.19, ry: 0.14, amp: 0.85, angle: -0.52),
    _TerrainHill(cx: 0.54, cy: 0.90, rx: 0.34, ry: 0.25, amp: 0.92, angle: 0.18),
    _TerrainHill(cx: 0.20, cy: 1.24, rx: 0.40, ry: 0.30, amp: 1.05, angle: -0.30),
    _TerrainHill(cx: 0.84, cy: 1.18, rx: 0.32, ry: 0.26, amp: 0.96, angle: 0.48),
  ];

  static const List<double> _levels = [
    0.16,
    0.29,
    0.42,
    0.55,
    0.68,
    0.82,
    0.96,
  ];

  static double _elevation(double u, double v) {
    double h = 0.0;
    for (final hill in _hills) {
      h += hill.sample(u, v);
    }
    return h;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;

    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF141416), Color(0xFF1E1E21)],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    canvas.save();
    canvas.clipRect(rect);

    final w = math.max(size.width, 120.0);
    final step = math.max(7.0, math.min(10.0, w / 44.0));
    final cols = (size.width / step).ceil() + 1;
    final rows = (size.height / step).ceil() + 1;

    final grid = List<double>.filled(rows * cols, 0.0);
    for (int r = 0; r < rows; r++) {
      final v = (r * step) / w;
      final rowOffset = r * cols;
      for (int c = 0; c < cols; c++) {
        final u = (c * step) / w;
        grid[rowOffset + c] = _elevation(u, v);
      }
    }

    final contourPaint = Paint()
      ..color = Colors.white.withValues(alpha: lineOpacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();

    Offset interp(
      double x1,
      double y1,
      double v1,
      double x2,
      double y2,
      double v2,
      double level,
    ) {
      final denom = v2 - v1;
      final t = denom.abs() < 1e-6
          ? 0.5
          : ((level - v1) / denom).clamp(0.0, 1.0);
      return Offset(x1 + (x2 - x1) * t, y1 + (y2 - y1) * t);
    }

    for (final level in _levels) {
      for (int r = 0; r < rows - 1; r++) {
        final y0 = r * step;
        final y1 = y0 + step;
        final row0 = r * cols;
        final row1 = (r + 1) * cols;

        for (int c = 0; c < cols - 1; c++) {
          final x0 = c * step;
          final x1 = x0 + step;

          final vTL = grid[row0 + c];
          final vTR = grid[row0 + c + 1];
          final vBR = grid[row1 + c + 1];
          final vBL = grid[row1 + c];

          int idx = 0;
          if (vTL >= level) idx |= 8;
          if (vTR >= level) idx |= 4;
          if (vBR >= level) idx |= 2;
          if (vBL >= level) idx |= 1;

          if (idx == 0 || idx == 15) continue;

          Offset top() => interp(x0, y0, vTL, x1, y0, vTR, level);
          Offset right() => interp(x1, y0, vTR, x1, y1, vBR, level);
          Offset bottom() => interp(x0, y1, vBL, x1, y1, vBR, level);
          Offset left() => interp(x0, y0, vTL, x0, y1, vBL, level);

          void seg(Offset a, Offset b) {
            path.moveTo(a.dx, a.dy);
            path.lineTo(b.dx, b.dy);
          }

          switch (idx) {
            case 1:
            case 14:
              seg(left(), bottom());
            case 2:
            case 13:
              seg(bottom(), right());
            case 3:
            case 12:
              seg(left(), right());
            case 4:
            case 11:
              seg(top(), right());
            case 6:
            case 9:
              seg(top(), bottom());
            case 7:
            case 8:
              seg(left(), top());
            case 5:
              final center = (vTL + vTR + vBR + vBL) * 0.25;
              if (center >= level) {
                seg(left(), top());
                seg(bottom(), right());
              } else {
                seg(left(), bottom());
                seg(top(), right());
              }
            case 10:
              final center = (vTL + vTR + vBR + vBL) * 0.25;
              if (center >= level) {
                seg(top(), right());
                seg(left(), bottom());
              } else {
                seg(left(), top());
                seg(bottom(), right());
              }
          }
        }
      }
    }

    canvas.drawPath(path, contourPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant TopographicBackgroundPainter oldDelegate) =>
      oldDelegate.lineOpacity != lineOpacity;
}

/// Builds the S-wave curve used for the bottom of the dark topographic header.
Path _buildDarkWaveBottomPath(Size size, double waveDepth) {
  final w = size.width;
  final base = size.height - waveDepth * 0.78;
  return Path()
    ..moveTo(0, base)
    ..cubicTo(
      w * 0.30,
      base - waveDepth * 1.15,
      w * 0.68,
      base + waveDepth * 1.05,
      w,
      base - waveDepth * 0.32,
    );
}

/// Clips the curved bottom edge of a header for the S-wave transition.
class WaveHeaderClipper extends CustomClipper<Path> {
  const WaveHeaderClipper({this.waveDepth = 36});

  final double waveDepth;

  @override
  Path getClip(Size size) {
    final path = _buildDarkWaveBottomPath(size, waveDepth);
    path
      ..lineTo(size.width, 0)
      ..lineTo(0, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant WaveHeaderClipper oldClipper) =>
      oldClipper.waveDepth != waveDepth;
}

/// Paints the metallic silver S-wave ribbon and upper charcoal-silver shadow arc
/// underneath the dark topographic header.
class SilverWaveRibbonPainter extends CustomPainter {
  const SilverWaveRibbonPainter({
    required this.headerHeight,
    this.waveDepth = 36,
    this.ribbonThickness = 32,
    this.fadeToWhite = false,
  });

  final double headerHeight;
  final double waveDepth;
  final double ribbonThickness;
  final bool fadeToWhite;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final base = headerHeight - waveDepth * 0.78;

    // Lower bright metallic silver ribbon extending below the dark wave
    final topY0 = base - 4;
    final topY1 = base - waveDepth * 1.15 - 4;
    final topY2 = base + waveDepth * 1.05 - 4;
    final topY3 = base - waveDepth * 0.32 - 4;

    final botY0 = base + ribbonThickness * 0.65;
    final botY1 = base - waveDepth * 0.85 + ribbonThickness * 0.8;
    final botY2 = base + waveDepth * 1.15 + ribbonThickness;
    final botY3 = base - waveDepth * 0.15 + ribbonThickness * 0.65;

    final ribbonPath = Path()
      ..moveTo(0, topY0)
      ..cubicTo(w * 0.30, topY1, w * 0.68, topY2, w, topY3)
      ..lineTo(w, botY3)
      ..cubicTo(w * 0.68, botY2, w * 0.30, botY1, 0, botY0)
      ..close();

    final rect = Offset.zero & size;
    final ribbonPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: fadeToWhite
            ? const [
                Color(0xFF7B7B82),
                Color(0xFFB4B4BA),
                Color(0xFFDCDCE0),
              ]
            : const [
                Color(0xFF56565C),
                Color(0xFF9C9CA3),
                Color(0xFFD2D2D8),
              ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(rect);

    canvas.drawPath(ribbonPath, ribbonPaint);

    // Optional soft silver-to-white atmospheric fade below the wave (Onboarding)
    if (fadeToWhite) {
      final fadeTop = base + ribbonThickness * 0.4;
      final fadeRect = Rect.fromLTRB(0, fadeTop, w, size.height);
      if (fadeRect.height > 0) {
        final fadePath = Path()
          ..moveTo(0, botY0 - 6)
          ..cubicTo(w * 0.30, botY1 - 6, w * 0.68, botY2 - 6, w, botY3 - 6)
          ..lineTo(w, size.height)
          ..lineTo(0, size.height)
          ..close();
        final fadePaint = Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFD8D8DC),
              Color(0xFFF3F3F5),
              Color(0xFFFFFFFF),
            ],
            stops: [0.0, 0.55, 1.0],
          ).createShader(fadeRect);
        canvas.drawPath(fadePath, fadePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant SilverWaveRibbonPainter oldDelegate) =>
      oldDelegate.headerHeight != headerHeight ||
      oldDelegate.waveDepth != waveDepth ||
      oldDelegate.ribbonThickness != ribbonThickness ||
      oldDelegate.fadeToWhite != fadeToWhite;
}

/// Paints the subtle dark-to-silver inner shadow crest on the bottom-left of the
/// dark topographic wave (matching the sculpted wave rim in the mockups).
class _DarkWaveRimPainter extends CustomPainter {
  const _DarkWaveRimPainter({required this.waveDepth});

  final double waveDepth;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final base = size.height - waveDepth * 0.78;
    final rimHeight = waveDepth * 1.1;

    final rimPath = Path()
      ..moveTo(0, base - rimHeight)
      ..cubicTo(
        w * 0.28,
        base - waveDepth * 1.95,
        w * 0.62,
        base + waveDepth * 0.35,
        w,
        base - waveDepth * 0.55,
      )
      ..lineTo(w, size.height + 4)
      ..lineTo(0, size.height + 4)
      ..close();

    final rimPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.14),
          Colors.white.withValues(alpha: 0.04),
          Colors.transparent,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Offset.zero & size);

    canvas.drawPath(rimPath, rimPaint);
  }

  @override
  bool shouldRepaint(covariant _DarkWaveRimPainter oldDelegate) =>
      oldDelegate.waveDepth != waveDepth;
}

/// Reusable dark topographic wave header used across Onboarding, Auth, Catalog, and Account.
class TopographicWaveHeader extends StatelessWidget {
  const TopographicWaveHeader({
    super.key,
    required this.height,
    required this.child,
    this.waveDepth = 34,
    this.ribbonThickness = 32,
    this.showSilverRibbon = true,
  });

  final double height;
  final Widget child;
  final double waveDepth;
  final double ribbonThickness;
  final bool showSilverRibbon;

  @override
  Widget build(BuildContext context) {
    final extraBottom = showSilverRibbon ? ribbonThickness * 1.15 : 0.0;

    return SizedBox(
      height: height + extraBottom,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (showSilverRibbon)
            Positioned.fill(
              child: CustomPaint(
                painter: SilverWaveRibbonPainter(
                  headerHeight: height,
                  waveDepth: waveDepth,
                  ribbonThickness: ribbonThickness,
                ),
              ),
            ),
          ClipPath(
            clipper: WaveHeaderClipper(waveDepth: waveDepth),
            child: SizedBox(
              height: height,
              width: double.infinity,
              child: CustomPaint(
                painter: const TopographicBackgroundPainter(),
                foregroundPainter: _DarkWaveRimPainter(waveDepth: waveDepth),
                child: SafeArea(
                  bottom: false,
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Circular metallic-rimmed TRIVA STORE emblem from the Onboarding & Header mockups.
class TrivaEmblem extends StatelessWidget {
  const TrivaEmblem({super.key, this.size = 132, this.compact = false});

  final double size;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFF9EA0A6),
            Color(0xFF3E3F44),
            Color(0xFFE0E1E5),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: EdgeInsets.all(compact ? 1.8 : 3.2),
      child: Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: Alignment(-0.2, -0.3),
            radius: 0.95,
            colors: [Color(0xFF1D1D20), Color(0xFF050506)],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size.square(size),
              painter: _EmblemOrbitPainter(compact: compact),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFFFF), Color(0xFFB5B7BD)],
                      ).createShader(bounds),
                      child: Text(
                        'T',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontSize: size * (compact ? 0.34 : 0.30),
                          fontWeight: FontWeight.w900,
                          height: 0.92,
                        ),
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: size * 0.015),
                      padding: EdgeInsets.symmetric(
                        horizontal: size * 0.024,
                        vertical: size * 0.032,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(size * 0.055),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.92),
                          width: compact ? 1.0 : 1.7,
                        ),
                        color: Colors.black,
                      ),
                      child: Icon(
                        Icons.apple,
                        color: Colors.white,
                        size: size * (compact ? 0.14 : 0.125),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: size * (compact ? 0.02 : 0.035)),
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFFFFF), Color(0xFFA8AAB2)],
                  ).createShader(bounds),
                  child: Text(
                    'TRIVA',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontSize: size * (compact ? 0.13 : 0.14),
                      fontWeight: FontWeight.w900,
                      letterSpacing: compact ? 1.0 : 2.2,
                      height: 1.0,
                    ),
                  ),
                ),
                if (!compact) ...[
                  SizedBox(height: size * 0.02),
                  Text(
                    '— S T O R E —',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white70,
                      fontSize: size * 0.056,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmblemOrbitPainter extends CustomPainter {
  const _EmblemOrbitPainter({required this.compact});

  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 1.2 : 2.2
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        colors: [Colors.white38, Colors.white, Colors.white60],
      ).createShader(Offset.zero & size);

    final centerY = compact ? h * 0.40 : h * 0.36;
    final path = Path()
      ..moveTo(w * 0.22, centerY + h * 0.04)
      ..cubicTo(
        w * 0.28,
        centerY + h * 0.14,
        w * 0.72,
        centerY + h * 0.09,
        w * 0.78,
        centerY - h * 0.03,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _EmblemOrbitPainter oldDelegate) =>
      oldDelegate.compact != compact;
}

/// Compact brand lockup ("Emblem + TRIVASTORE") used in headers.
class TrivaBrandLockup extends StatelessWidget {
  const TrivaBrandLockup({super.key, this.fontSize = 18});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TrivaEmblem(size: fontSize * 1.9, compact: true),
        const SizedBox(width: 8),
        Text(
          'TRIVASTORE',
          style: GoogleFonts.plusJakartaSans(
            color: Colors.white,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }
}
