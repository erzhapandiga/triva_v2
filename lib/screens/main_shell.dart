import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/animations.dart';
import '../widgets/main_bottom_nav.dart';
import 'account/account_screen.dart';
import 'ai_advisor/ai_advisor_sheet.dart';
import 'cart/cart_screen.dart';
import 'catalog/catalog_screen.dart';
import 'home/home_screen.dart';
import 'notifications/notifications_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key, required this.appState});

  final TrivaStoreState appState;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen>
    with SingleTickerProviderStateMixin {
  // Replays a short fade/rise whenever the tab changes. IndexedStack keeps
  // each tab's state (scroll position, search text) intact.
  late final AnimationController _tabFade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
    value: 1,
  );
  late int _lastIndex = widget.appState.currentTabIndex;

  @override
  void dispose() {
    _tabFade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final index = widget.appState.currentTabIndex;
        if (index != _lastIndex) {
          _lastIndex = index;
          _tabFade.forward(from: 0);
        }
        // The cart tab has its own checkout bar at the bottom.
        final showChatFab = index != 2;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              FadeTransition(
                opacity: CurvedAnimation(
                  parent: _tabFade,
                  curve: Curves.easeOut,
                ),
                child: AnimatedBuilder(
                  animation: _tabFade,
                  builder: (_, child) => Transform.translate(
                    offset: Offset(
                      0,
                      12 * (1 - Curves.easeOutCubic.transform(_tabFade.value)),
                    ),
                    child: child,
                  ),
                  child: IndexedStack(
                    index: index,
                    children: [
                      HomeScreen(appState: widget.appState),
                      CatalogScreen(appState: widget.appState),
                      CartScreen(appState: widget.appState),
                      NotificationsScreen(appState: widget.appState),
                      AccountScreen(appState: widget.appState),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 16,
                bottom: 14,
                child: AnimatedSlide(
                  offset: showChatFab ? Offset.zero : const Offset(0, 2),
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  child: AnimatedOpacity(
                    opacity: showChatFab ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: IgnorePointer(
                      ignoring: !showChatFab,
                      child: AiChatFab(
                        onTap: () =>
                            showAiAdvisorSheet(context, widget.appState),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: MainBottomNav(
            currentIndex: index,
            cartCount: widget.appState.totalCartBadgeCount,
            unreadNotifications: widget.appState.unreadNotificationCount,
            onTap: widget.appState.setTabIndex,
          ),
        );
      },
    );
  }
}

/// Floating "Tanya AI" chatbot button with a soft pulsing halo.
class AiChatFab extends StatefulWidget {
  const AiChatFab({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  State<AiChatFab> createState() => _AiChatFabState();
}

class _AiChatFabState extends State<AiChatFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Buka TRIVA AI Chatbot',
      child: PressableScale(
        onTap: widget.onTap,
        scale: 0.9,
        child: SizedBox(
          width: 64,
          height: 64,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _pulse,
                builder: (_, _) {
                  final t = _pulse.value;
                  return Container(
                    width: 50 + 14 * t,
                    height: 50 + 14 * t,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryBlack
                          .withValues(alpha: 0.18 * (1 - t)),
                    ),
                  );
                },
              ),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF3A3A3F), AppColors.primaryBlack],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.25),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: AnimatedBuilder(
                  animation: _pulse,
                  builder: (_, child) => Transform.rotate(
                    angle: math.sin(_pulse.value * math.pi * 2) * 0.12,
                    child: child,
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
