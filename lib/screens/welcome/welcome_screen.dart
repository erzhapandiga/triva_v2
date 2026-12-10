import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animations.dart';
import '../../widgets/iphone_device_graphic.dart';
import '../../widgets/topographic_header.dart';
import '../main_shell.dart';

/// Shown right after sign in / sign up: greets the user, fans out three
/// devices, then opens the main menu through a circular reveal.
/// Tapping anywhere skips ahead.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.appState});

  final TrivaStoreState appState;

  static const Duration holdDuration = Duration(milliseconds: 2400);

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fan = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();

  Timer? _timer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(WelcomeScreen.holdDuration, _enterShell);
  }

  void _enterShell() {
    if (_navigated || !mounted) return;
    _navigated = true;
    _timer?.cancel();
    Navigator.of(context).pushAndRemoveUntil(
      CircularRevealRoute<void>(
        center: const Alignment(0, 0.9),
        builder: (_) => MainShellScreen(appState: widget.appState),
      ),
      (route) => false,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.appState.userName;

    return Scaffold(
      backgroundColor: AppColors.headerDarkStart,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _enterShell,
        child: CustomPaint(
          painter: const TopographicBackgroundPainter(lineOpacity: 0.07),
          child: SafeArea(
            child: SizedBox.expand(
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  AnimatedBuilder(
                    animation: _fan,
                    builder: (_, _) {
                      final t = Curves.easeOutBack.transform(_fan.value);
                      return SizedBox(
                        height: 190,
                        width: 280,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            _fanned(const Color(0xFF453C4F), -1, t),
                            _fanned(const Color(0xFF4A6B82), 1, t),
                            Transform.scale(
                              scale: 0.7 + 0.3 * t,
                              child: const IPhoneDeviceGraphic(
                                bodyColor: Color(0xFFBDB3A4),
                                isPro: true,
                                hasDynamicIsland: true,
                                height: 170,
                                showDualView: false,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 36),
                  const FadeSlideIn(
                    delay: Duration(milliseconds: 350),
                    child: Text(
                      'Selamat datang kembali,',
                      style: TextStyle(color: Colors.white70, fontSize: 15),
                    ),
                  ),
                  const SizedBox(height: 4),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 500),
                    child: Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const FadeSlideIn(
                    delay: Duration(milliseconds: 700),
                    child: Text(
                      'Menyiapkan rekomendasi iPhone untukmu...',
                      style: TextStyle(color: Colors.white54, fontSize: 12.5),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const FadeSlideIn(
                    delay: Duration(milliseconds: 800),
                    child: TypingDots(color: Colors.white),
                  ),
                  const Spacer(flex: 3),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 18),
                    child: Text(
                      'Ketuk untuk lanjut',
                      style: TextStyle(color: Colors.white38, fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fanned(Color color, int side, double t) {
    return Transform.translate(
      offset: Offset(side * 70 * t, 14 * t),
      child: Transform.rotate(
        angle: side * 0.22 * t,
        child: Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: IPhoneDeviceGraphic(
            bodyColor: color,
            isPro: true,
            hasDynamicIsland: true,
            height: 140,
            showDualView: false,
          ),
        ),
      ),
    );
  }
}
