import 'package:material_ui/material_ui.dart';

/// Vector-drawn certified iPhone illustration showing both the back camera
/// finish and front OLED display, matching the product cards in the mockups.
class IPhoneDeviceGraphic extends StatelessWidget {
  const IPhoneDeviceGraphic({
    super.key,
    required this.bodyColor,
    this.isPro = true,
    this.hasDynamicIsland = false,
    this.height = 110,
    this.showDualView = true,
  });

  final Color bodyColor;
  final bool isPro;
  final bool hasDynamicIsland;
  final double height;
  final bool showDualView;

  @override
  Widget build(BuildContext context) {
    final phoneW = height * 0.48;
    final totalW = showDualView ? phoneW * 1.65 : phoneW;

    return SizedBox(
      width: totalW,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (showDualView)
            Positioned(
              left: 0,
              child: _PhoneFront(
                width: phoneW * 0.92,
                height: height * 0.92,
                hasDynamicIsland: hasDynamicIsland,
                accentColor: bodyColor,
              ),
            ),
          Positioned(
            right: showDualView ? 0 : null,
            child: _PhoneBack(
              width: phoneW,
              height: height,
              bodyColor: bodyColor,
              isPro: isPro,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhoneBack extends StatelessWidget {
  const _PhoneBack({
    required this.width,
    required this.height,
    required this.bodyColor,
    required this.isPro,
  });

  final double width;
  final double height;
  final Color bodyColor;
  final bool isPro;

  @override
  Widget build(BuildContext context) {
    final hsl = HSLColor.fromColor(bodyColor);
    final darker = hsl
        .withLightness((hsl.lightness - 0.12).clamp(0.05, 0.9))
        .toColor();
    final lighter = hsl
        .withLightness((hsl.lightness + 0.10).clamp(0.1, 0.95))
        .toColor();
    final isLightBody = bodyColor.computeLuminance() > 0.55;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(width * 0.19),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [lighter, bodyColor, darker],
        ),
        border: Border.all(
          color: isLightBody
              ? const Color(0xFFB8BAC2)
              : Colors.white.withValues(alpha: 0.25),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 8,
            offset: const Offset(2, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Camera island top-left
          Positioned(
            top: height * 0.055,
            left: width * 0.09,
            child: Container(
              width: width * 0.44,
              height: width * 0.44,
              decoration: BoxDecoration(
                color: darker.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(width * 0.11),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                  width: 0.8,
                ),
              ),
              padding: EdgeInsets.all(width * 0.045),
              child: isPro
                  ? Stack(
                      children: [
                        Positioned(
                          top: 0,
                          left: 0,
                          child: _CameraLens(size: width * 0.155),
                        ),
                        Positioned(
                          bottom: 0,
                          left: 0,
                          child: _CameraLens(size: width * 0.155),
                        ),
                        Positioned(
                          top: width * 0.085,
                          right: 0,
                          child: _CameraLens(size: width * 0.155),
                        ),
                      ],
                    )
                  : Stack(
                      children: [
                        Positioned(
                          top: 0,
                          left: 0,
                          child: _CameraLens(size: width * 0.16),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: _CameraLens(size: width * 0.16),
                        ),
                      ],
                    ),
            ),
          ),
          // Subtle centered Apple-style emblem dot/mark
          Center(
            child: Icon(
              Icons.apple,
              size: width * 0.22,
              color: isLightBody
                  ? Colors.black.withValues(alpha: 0.22)
                  : Colors.white.withValues(alpha: 0.22),
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraLens extends StatelessWidget {
  const _CameraLens({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF0A0A0C),
        border: Border.all(color: const Color(0xFF5C5E66), width: 1.0),
      ),
      child: Center(
        child: Container(
          width: size * 0.42,
          height: size * 0.42,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [Color(0xFF3E6189), Color(0xFF0D1420)],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhoneFront extends StatelessWidget {
  const _PhoneFront({
    required this.width,
    required this.height,
    required this.hasDynamicIsland,
    required this.accentColor,
  });

  final double width;
  final double height;
  final bool hasDynamicIsland;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF101114),
        borderRadius: BorderRadius.circular(width * 0.19),
        border: Border.all(color: const Color(0xFF45474D), width: 1.4),
      ),
      padding: EdgeInsets.all(width * 0.055),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(width * 0.14),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(const Color(0xFF1E3B68), accentColor, 0.35)!,
                const Color(0xFF0E182A),
                const Color(0xFFDDE6F2),
              ],
              stops: const [0.0, 0.52, 1.0],
            ),
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: Container(
              margin: EdgeInsets.only(top: hasDynamicIsland ? 4 : 0),
              width: width * (hasDynamicIsland ? 0.34 : 0.44),
              height: height * (hasDynamicIsland ? 0.055 : 0.048),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: hasDynamicIsland
                    ? BorderRadius.circular(20)
                    : const BorderRadius.vertical(bottom: Radius.circular(6)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
