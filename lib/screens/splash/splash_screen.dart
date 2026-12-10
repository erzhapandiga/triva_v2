import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animations.dart';
import '../../widgets/topographic_header.dart';
import '../onboarding/onboarding_screen.dart';

/// Animated loading screen shown on app launch: the emblem springs in inside
/// a spinning metallic ring, the wordmark tightens into place and a progress
/// bar fills while status messages cycle. Then it fades into onboarding.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.appState});

  final TrivaStoreState appState;

  static const Duration totalDuration = Duration(milliseconds: 3000);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: SplashScreen.totalDuration,
  );
  late final AnimationController _ring = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  static const _messages = [
    'Menyiapkan katalog iPhone...',
    'Memeriksa stok unit certified...',
    'Menghubungkan TRIVA AI...',
    'Siap!',
  ];

  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _intro.forward();
    _intro.addStatusListener((status) {
      if (status == AnimationStatus.completed) _goNext();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _ring.stop();
    } else if (!_ring.isAnimating) {
      _ring.repeat();
    }
  }

  void _goNext() {
    if (_navigated || !mounted) return;
    _navigated = true;
    Navigator.of(context).pushReplacement(
      FadeScaleRoute<void>(
        duration: const Duration(milliseconds: 700),
        builder: (_) => OnboardingScreen(appState: widget.appState),
      ),
    );
  }

  @override
  void dispose() {
    _intro.dispose();
    _ring.dispose();
    super.dispose();
  }

  double _interval(double begin, double end, [Curve curve = Curves.linear]) {
    final t = ((_intro.value - begin) / (end - begin)).clamp(0.0, 1.0);
    return curve.transform(t);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.headerDarkStart,
      body: AnimatedBuilder(
        animation: Listenable.merge([_intro, _ring]),
        builder: (context, _) {
          final emblemT = _interval(0.0, 0.35, Curves.elasticOut);
          final emblemFade = _interval(0.0, 0.15);
          final wordT = _interval(0.25, 0.55, Curves.easeOutCubic);
          final barT = _interval(0.3, 0.95, Curves.easeInOutCubic);
          final glow = _interval(0.0, 0.4);
          final msgIndex =
              (barT * (_messages.length - 1)).round().clamp(0, _messages.length - 1);

          return Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: TopographicBackgroundPainter(
                  lineOpacity: 0.04 + 0.06 * glow,
                ),
              ),
              // Soft radial spotlight behind the emblem.
              Center(
                child: Container(
                  width: 340,
                  height: 340,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.10 * glow),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    const Spacer(flex: 3),
                    Opacity(
                      opacity: emblemFade,
                      child: Transform.scale(
                        scale: 0.55 + 0.45 * emblemT,
                        child: SizedBox(
                          width: 190,
                          height: 190,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Transform.rotate(
                                angle: _ring.value * math.pi * 2,
                                child: CustomPaint(
                                  size: const Size.square(190),
                                  painter: _MetallicRingPainter(),
                                ),
                              ),
                              const TrivaEmblem(size: 150),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Opacity(
                      opacity: wordT,
                      child: Transform.translate(
                        offset: Offset(0, 16 * (1 - wordT)),
                        child: Text(
                          'TRIVASTORE',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2 + 12 * (1 - wordT),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Opacity(
                      opacity: wordT,
                      child: const Text(
                        'Certified Pre-Owned iPhone',
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 12.5,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Spacer(flex: 3),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 56),
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Stack(
                              children: [
                                Container(
                                  height: 4,
                                  color: Colors.white.withValues(alpha: 0.12),
                                ),
                                FractionallySizedBox(
                                  widthFactor: barT,
                                  child: Container(
                                    height: 4,
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.silverMid,
                                          Colors.white,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 250),
                                  layoutBuilder: (current, previous) => Stack(
                                    alignment: Alignment.centerLeft,
                                    children: [...previous, ?current],
                                  ),
                                  child: Text(
                                    _messages[msgIndex],
                                    key: ValueKey(msgIndex),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${(barT * 100).round()}%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A partial ring with a silver sweep gradient that reads as a spinner.
class _MetallicRingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.white.withValues(alpha: 0.08);
    canvas.drawCircle(rect.center, size.width / 2 - 3, track);

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.butt
      ..shader = const SweepGradient(
        colors: [
          Colors.transparent,
          AppColors.silverMid,
          Colors.white,
        ],
        stops: [0.0, 0.6, 1.0],
      ).createShader(rect);
    canvas.drawArc(
      rect.deflate(3),
      0,
      math.pi * 1.6,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _MetallicRingPainter oldDelegate) => false;
}
