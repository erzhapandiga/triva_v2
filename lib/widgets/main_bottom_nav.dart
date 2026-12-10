import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Clean white bottom navigation bar matching the TRIVASTORE UI mockups.
class MainBottomNav extends StatelessWidget {
  const MainBottomNav({
    super.key,
    required this.currentIndex,
    required this.cartCount,
    required this.unreadNotifications,
    required this.onTap,
  });

  final int currentIndex;
  final int cartCount;
  final int unreadNotifications;
  final ValueChanged<int> onTap;

  static const _items = <_NavEntry>[
    _NavEntry('Beranda', Icons.home_outlined, Icons.home_rounded),
    _NavEntry('Kategori', Icons.grid_view_outlined, Icons.grid_view_rounded),
    _NavEntry(
      'Keranjang',
      Icons.shopping_bag_outlined,
      Icons.shopping_bag_rounded,
    ),
    _NavEntry(
      'Notifikasi',
      Icons.notifications_none_rounded,
      Icons.notifications_rounded,
    ),
    _NavEntry('Akun', Icons.person_outline_rounded, Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: AppColors.borderLight, width: 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: List.generate(_items.length, (index) {
              final entry = _items[index];
              final isActive = currentIndex == index;
              final badge = index == 2
                  ? (cartCount > 0
                      ? (cartCount > 99 ? '99+' : '$cartCount')
                      : null)
                  : null;
              final dot = index == 3 && unreadNotifications > 0;

              return Expanded(
                child: Semantics(
                  selected: isActive,
                  button: true,
                  label: entry.label,
                  child: InkWell(
                    onTap: () => onTap(index),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _IconWithBadge(
                          icon: isActive ? entry.activeIcon : entry.icon,
                          color: isActive
                              ? AppColors.primaryBlack
                              : AppColors.textPrimary.withValues(alpha: 0.72),
                          badge: badge,
                          dot: dot,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          entry.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight:
                                isActive ? FontWeight.w800 : FontWeight.w500,
                            color: isActive
                                ? AppColors.primaryBlack
                                : AppColors.textPrimary.withValues(alpha: 0.75),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _IconWithBadge extends StatelessWidget {
  const _IconWithBadge({
    required this.icon,
    required this.color,
    this.badge,
    this.dot = false,
  });

  final IconData icon;
  final Color color;
  final String? badge;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon, size: 23, color: color),
        if (badge != null)
          Positioned(
            right: -8,
            top: -5,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              decoration: BoxDecoration(
                color: AppColors.badgeRed,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 1.4),
              ),
              child: Text(
                badge!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        if (dot)
          Positioned(
            right: -1,
            top: -1,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.badgeRed,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.2),
              ),
            ),
          ),
      ],
    );
  }
}

class _NavEntry {
  const _NavEntry(this.label, this.icon, this.activeIcon);

  final String label;
  final IconData icon;
  final IconData activeIcon;
}
