import 'package:material_ui/material_ui.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animations.dart';
import '../../widgets/pill_button.dart';
import '../../widgets/topographic_header.dart';
import '../auth/sign_in_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key, required this.appState});

  final TrivaStoreState appState;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final waveHeaderHeight = screenHeight * 0.60;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Full-screen silver wave fading smoothly down into white
          Positioned.fill(
            child: CustomPaint(
              painter: SilverWaveRibbonPainter(
                headerHeight: waveHeaderHeight,
                waveDepth: 48,
                ribbonThickness: 42,
                fadeToWhite: true,
              ),
            ),
          ),
          // Dark topographic upper canvas clipped by S-wave
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: waveHeaderHeight,
            child: ClipPath(
              clipper: const WaveHeaderClipper(waveDepth: 48),
              child: const CustomPaint(
                painter: TopographicBackgroundPainter(lineOpacity: 0.09),
                child: SafeArea(
                  bottom: false,
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: FloatingBob(
                        amplitude: 7,
                        child: TrivaEmblem(size: 168),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Bottom welcome title + Get Started pill button
          Positioned(
            top: waveHeaderHeight + 24,
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 36),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),
                    const FadeSlideIn(
                      delay: Duration(milliseconds: 220),
                      child: Text(
                        'Welcome To\nTRIVA STORE',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          height: 1.18,
                          letterSpacing: -0.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 420),
                      child: SizedBox(
                        width: 230,
                        child: PillButton(
                          label: 'Get Started',
                          height: 48,
                          onPressed: () {
                            Navigator.of(context).pushReplacement(
                              FadeScaleRoute<void>(
                                builder: (_) => SignInScreen(appState: appState),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const Spacer(flex: 2),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
