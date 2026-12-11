import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/dummy_data.dart';
import '../../models/voucher.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/page_scaffold_parts.dart';

void openVouchersScreen(BuildContext context, TrivaStoreState appState) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => VouchersScreen(appState: appState)),
  );
}

class VouchersScreen extends StatelessWidget {
  const VouchersScreen({super.key, required this.appState});

  final TrivaStoreState appState;

  Future<void> _copyCode(BuildContext context, StoreVoucher voucher) async {
    await Clipboard.setData(ClipboardData(text: voucher.code));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Kode ${voucher.code} disalin')));
  }

  @override
  Widget build(BuildContext context) {
    final vouchers = DummyData.vouchers;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          TopoPageHeader(
            title: 'Voucher Saya',
            subtitle: '${vouchers.length} voucher tersedia',
          ),
          Expanded(
            child: vouchers.isEmpty
                ? const _EmptyVouchers()
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                    children: [
                      const Text(
                        'Promo yang bisa kamu gunakan',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final voucher in vouchers) ...[
                        _VoucherCard(
                          voucher: voucher,
                          onCopy: () => _copyCode(context, voucher),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _EmptyVouchers extends StatelessWidget {
  const _EmptyVouchers();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_offer_outlined,
              size: 52,
              color: AppColors.textSecondary,
            ),
            SizedBox(height: 12),
            Text(
              'Belum ada voucher tersedia',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 6),
            Text(
              'Voucher promo akan muncul di sini saat tersedia.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoucherCard extends StatelessWidget {
  const _VoucherCard({required this.voucher, required this.onCopy});

  final StoreVoucher voucher;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
            decoration: const BoxDecoration(
              color: AppColors.primaryBlack,
              borderRadius: BorderRadius.vertical(top: Radius.circular(19)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.local_offer_rounded,
                    color: Colors.white,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        voucher.title,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        voucher.discountLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  voucher.description,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 15,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        voucher.expiryLabel,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.inputFill,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          voucher.code,
                          style: const TextStyle(
                            fontSize: 14,
                            letterSpacing: 1,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primaryBlack,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      onPressed: onCopy,
                      icon: const Icon(Icons.copy_rounded, size: 16),
                      label: const Text('Salin'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryBlack,
                        textStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
