import 'package:material_ui/material_ui.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/page_scaffold_parts.dart';
import '../orders/orders_screen.dart';
import '../wishlist/wishlist_screen.dart';
import 'vouchers_screen.dart';

class AccountSummaryScreen extends StatelessWidget {
  const AccountSummaryScreen({super.key, required this.appState});

  final TrivaStoreState appState;

  void _openOrders(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => OrdersScreen(appState: appState)),
    );
  }

  void _openVouchers(BuildContext context) {
    openVouchersScreen(context, appState);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) => Column(
          children: [
            const TopoPageHeader(
              title: 'Ringkasan Akun',
              subtitle: 'Aktivitas dan simpanan akunmu',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                children: [
                  const Text(
                    'Aktivitas Akun',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SummaryDestination(
                    key: const ValueKey('summary-orders'),
                    icon: Icons.receipt_long_outlined,
                    title: 'Pesanan Saya',
                    subtitle: '${appState.ordersCount} pesanan',
                    count: appState.ordersCount,
                    onTap: () => _openOrders(context),
                  ),
                  const SizedBox(height: 10),
                  _SummaryDestination(
                    key: const ValueKey('summary-wishlist'),
                    icon: Icons.favorite_border_rounded,
                    title: 'Wishlist Saya',
                    subtitle: 'Produk yang kamu simpan',
                    count: appState.wishlistCount,
                    onTap: () => openWishlistScreen(context, appState),
                  ),
                  const SizedBox(height: 10),
                  _SummaryDestination(
                    key: const ValueKey('summary-vouchers'),
                    icon: Icons.local_offer_outlined,
                    title: 'Voucher',
                    subtitle: 'Voucher aktif siap dipakai',
                    count: appState.vouchersCount,
                    onTap: () => _openVouchers(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryDestination extends StatelessWidget {
  const _SummaryDestination({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.count,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderLight),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.inputFill,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: AppColors.primaryBlack, size: 22),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 6),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textSecondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
