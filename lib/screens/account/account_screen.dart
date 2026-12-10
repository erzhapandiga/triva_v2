import 'package:material_ui/material_ui.dart';
import '../../data/dummy_data.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pill_button.dart';
import '../../widgets/topographic_header.dart';
import '../ai_advisor/ai_advisor_sheet.dart';
import '../auth/sign_in_screen.dart';
import '../orders/orders_screen.dart';
import '../tracking/tracking_screen.dart';
import '../product_detail/product_detail_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, required this.appState});

  final TrivaStoreState appState;

  void _showWishlistModal(BuildContext context) {
    final wishlisted = DummyData.products
        .where((p) => appState.isWishlisted(p.id))
        .toList();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Wishlist Saya',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            if (wishlisted.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'Belum ada unit di wishlist kamu.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              )
            else
              ...wishlisted.map(
                (p) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    p.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${p.grade} • Battery ${p.batteryHealth}% • ${formatRupiah(p.price)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ProductDetailScreen(
                          product: p,
                          appState: appState,
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showSimpleInfoDialog(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        content: Text(
          body,
          style: const TextStyle(
            fontSize: 13.5,
            color: AppColors.textSecondary,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Tutup',
              style: TextStyle(
                color: AppColors.primaryBlack,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Dark Topographic Wave Profile Header matching mockup
          TopographicWaveHeader(
            height: 215,
            waveDepth: 34,
            ribbonThickness: 32,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 14, 24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        onPressed: () => showAiAdvisorSheet(
                          context,
                          appState,
                        ),
                        tooltip: 'TRIVA AI Advisor & Pengaturan Key',
                        icon: const Icon(
                          Icons.settings_outlined,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFD1D1D6),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.person_rounded,
                            size: 42,
                            color: Color(0xFF636366),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              appState.userName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              appState.userEmail,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white70,
                        size: 24,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          Transform.translate(
            offset: const Offset(0, -24),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                children: [
                  // Elevated dark summary card (Ringkasan Akun) overlapping wave
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF1F1F22),
                          Color(0xFF121214),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Ringkasan Akun',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _showSimpleInfoDialog(
                                context,
                                title: 'Ringkasan Akun',
                                body:
                                    'Total ${appState.ordersCount} pesanan, ${appState.wishlistCount} unit di wishlist, dan ${appState.vouchersCount} voucher aktif siap dipakai.',
                              ),
                              child: const Text(
                                'Lihat Detail >',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _AccountStat(
                              icon: Icons.shopping_cart_outlined,
                              value: '${appState.ordersCount}',
                              label: 'Pesanan',
                            ),
                            _AccountStat(
                              icon: Icons.favorite_border_rounded,
                              value: '${appState.wishlistCount}',
                              label: 'Wishlist',
                            ),
                            _AccountStat(
                              icon: Icons.star_border_rounded,
                              value: '${appState.vouchersCount}',
                              label: 'Voucher',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 16),

                // White rounded menu list
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: AppTheme.cardShadow,
                  ),
                  child: Material(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        _MenuRow(
                          icon: Icons.receipt_long_outlined,
                          title: 'Pesanan Saya',
                          badge: appState.activeOrderCount > 0
                              ? '${appState.activeOrderCount}'
                              : null,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => OrdersScreen(appState: appState),
                            ),
                          ),
                        ),
                        const Divider(height: 1, color: AppColors.borderLight),
                        _MenuRow(
                          icon: Icons.local_shipping_outlined,
                          title: 'Lacak Paket',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const TrackingScreen(),
                            ),
                          ),
                        ),
                        const Divider(height: 1, color: AppColors.borderLight),
                        _MenuRow(
                          icon: Icons.favorite_border_rounded,
                          title: 'Wishlist Saya',
                          onTap: () => _showWishlistModal(context),
                        ),
                        const Divider(height: 1, color: AppColors.borderLight),
                        _MenuRow(
                          icon: Icons.location_on_outlined,
                          title: 'Alamat Saya',
                          onTap: () => _showSimpleInfoDialog(
                            context,
                            title: 'Alamat Pengiriman',
                            body:
                                'Alamat pengiriman diisi saat checkout. Ongkos kirim dihitung otomatis lewat RajaOngkir (JNE, SiCepat, J&T, POS, AnterAja).',
                          ),
                        ),
                        const Divider(height: 1, color: AppColors.borderLight),
                        _MenuRow(
                          icon: Icons.support_agent_rounded,
                          title: 'Pusat Bantuan (Chat AI)',
                          onTap: () => showAiAdvisorSheet(context, appState),
                        ),
                        const Divider(height: 1, color: AppColors.borderLight),
                        _MenuRow(
                          icon: Icons.tune_rounded,
                          title: 'Pengaturan',
                          onTap: () => showAiAdvisorSheet(context, appState),
                        ),
                        const Divider(height: 1, color: AppColors.borderLight),
                        _MenuRow(
                          icon: Icons.info_outline_rounded,
                          title: 'Tentang TRIVASTORE',
                          onTap: () => _showSimpleInfoDialog(
                            context,
                            title: 'Tentang TRIVASTORE',
                            body:
                                'TRIVASTORE adalah marketplace iPhone pre-owned tersertifikasi dengan QC 32 titik, 100% original Apple, garansi pengembalian 30 hari, pembayaran aman via Midtrans, pelacakan paket via RajaOngkir, serta asisten TRIVA AI bertenaga Gemini.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Soft-red Keluar button
                PillButton(
                  label: 'Keluar',
                  backgroundColor: AppColors.logoutBg,
                  foregroundColor: AppColors.logoutText,
                  icon: Icons.logout_rounded,
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute<void>(
                        builder: (_) => SignInScreen(appState: appState),
                      ),
                      (route) => false,
                    );
                  },
                ),
              ],
            ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountStat extends StatelessWidget {
  const _AccountStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primaryBlack, size: 22),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badge != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.badgeRed,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badge!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textSecondary,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}
