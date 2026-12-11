import 'package:material_ui/material_ui.dart';

import '../../models/cart_item.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/iphone_device_graphic.dart';
import '../../widgets/pill_button.dart';
import '../../widgets/topographic_header.dart';
import '../checkout/checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.appState});

  final TrivaStoreState appState;

  void _openCheckout(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CheckoutScreen(appState: appState),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = appState.cartItems;
    final topPad = MediaQuery.paddingOf(context).top;
    final headerHeight = topPad + 86;

    return Stack(
      children: [
        // Dark topographic header behind the rounded sheet
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: headerHeight + 28,
          child: CustomPaint(
            painter: const TopographicBackgroundPainter(),
            child: const SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.only(bottom: 24),
                child: Center(
                  child: Text(
                    'Keranjang',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        // Rounded-top sheet overlapping the dark header
        Positioned.fill(
          top: headerHeight,
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Expanded(
                  child: items.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(28),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.shopping_cart_outlined,
                                  size: 54,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Keranjang kamu masih kosong',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Temukan iPhone Grade A pilihan dengan garansi 30 hari.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                SizedBox(
                                  width: 200,
                                  child: PillButton(
                                    label: 'Jelajahi Katalog',
                                    height: 44,
                                    onPressed: () => appState.setTabIndex(1),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                          children: [
                            _VoucherEntry(appState: appState),
                            const SizedBox(height: 12),
                            for (final item in items) ...[
                              _CartItemCard(
                                item: item,
                                isWishlisted: appState.isWishlisted(
                                  item.product.id,
                                ),
                                onToggleSelect: () =>
                                    appState.toggleCartSelection(item.id),
                                onToggleWishlist: () =>
                                    appState.toggleWishlist(item.product.id),
                                onDecrement: () =>
                                    appState.updateCartQuantity(item.id, -1),
                                onIncrement: () =>
                                    appState.updateCartQuantity(item.id, 1),
                              ),
                              const SizedBox(height: 12),
                            ],
                          ],
                        ),
                ),
                // Bottom dynamic summary + Checkout Sekarang
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(22),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 12,
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (appState.appliedVoucher != null) ...[
                        _CartSummaryRow(
                          label: 'Subtotal Produk',
                          value: formatRupiah(appState.selectedCartSubtotal),
                        ),
                        const SizedBox(height: 6),
                        _CartSummaryRow(
                          label: 'Voucher ${appState.appliedVoucher!.code}',
                          value:
                              '- ${formatRupiah(appState.selectedCartVoucherDiscount)}',
                          isDiscount: true,
                        ),
                        const SizedBox(height: 8),
                      ],
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Produk Terpilih',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            formatRupiah(
                              appState.selectedCartDiscountedSubtotal,
                            ),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      PillButton(
                        label: 'Checkout Sekarang',
                        backgroundColor: appState.hasCheckedCartItems
                            ? AppColors.primaryBlack
                            : AppColors.silverMid,
                        onPressed: appState.hasCheckedCartItems
                            ? () => _openCheckout(context)
                            : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _VoucherEntry extends StatefulWidget {
  const _VoucherEntry({required this.appState});

  final TrivaStoreState appState;

  @override
  State<_VoucherEntry> createState() => _VoucherEntryState();
}

class _VoucherEntryState extends State<_VoucherEntry> {
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _applyVoucher() {
    final error = widget.appState.applyVoucherCode(_codeController.text);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? 'Voucher berhasil diterapkan ke keranjang.'),
      ),
    );
    if (error == null) {
      _codeController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final voucher = widget.appState.appliedVoucher;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppTheme.cardShadow,
      ),
      child: voucher == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Punya kode voucher?',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Masukkan kode voucher yang tersedia di halaman Akun.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Column(
                  children: [
                    TextField(
                      controller: _codeController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        hintText: 'Contoh: TRIVA350',
                        isDense: true,
                        filled: true,
                        fillColor: AppColors.inputFill,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 13,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    PillButton(
                      label: 'Terapkan',
                      height: 44,
                      onPressed: _applyVoucher,
                    ),
                  ],
                ),
              ],
            )
          : Row(
              children: [
                const Icon(
                  Icons.local_offer_rounded,
                  color: AppColors.primaryBlack,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${voucher.code} diterapkan',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Hemat ${formatRupiah(widget.appState.selectedCartVoucherDiscount)}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Hapus voucher',
                  onPressed: widget.appState.removeAppliedVoucher,
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
    );
  }
}

class _CartSummaryRow extends StatelessWidget {
  const _CartSummaryRow({
    required this.label,
    required this.value,
    this.isDiscount = false,
  });

  final String label;
  final String value;
  final bool isDiscount;

  @override
  Widget build(BuildContext context) {
    final color = isDiscount ? AppColors.primaryBlack : AppColors.textSecondary;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: color)),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isDiscount ? FontWeight.w800 : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({
    required this.item,
    required this.isWishlisted,
    required this.onToggleSelect,
    required this.onToggleWishlist,
    required this.onDecrement,
    required this.onIncrement,
  });

  final CartItem item;
  final bool isWishlisted;
  final VoidCallback onToggleSelect;
  final VoidCallback onToggleWishlist;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Rounded black checkbox
          GestureDetector(
            onTap: onToggleSelect,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: item.isSelected
                    ? AppColors.primaryBlack
                    : AppColors.inputFill,
                borderRadius: BorderRadius.circular(6),
              ),
              child: item.isSelected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: Colors.white,
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 10),
          // Product thumbnail
          Container(
            width: 72,
            height: 82,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: IPhoneDeviceGraphic(
                bodyColor: item.selectedColor,
                isPro: item.product.isProModel,
                hasDynamicIsland: item.product.hasDynamicIsland,
                height: 62,
                showDualView: true,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${item.product.series} ${item.selectedStorage}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: onToggleWishlist,
                      child: Icon(
                        isWishlisted ? Icons.favorite : Icons.favorite_border,
                        size: 18,
                        color: isWishlisted
                            ? AppColors.badgeRed
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 13,
                      color: AppColors.starAmber,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      item.product.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 5,
                  runSpacing: 4,
                  children: [
                    _MiniGreyBadge('Battery ${item.product.batteryHealth}%'),
                    _MiniGreyBadge(item.product.grade),
                    _MiniGreyBadge(item.selectedColorName),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      formatRupiah(item.unitPrice),
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.inputFill,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _StepperBtn(icon: Icons.remove, onTap: onDecrement),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              '${item.quantity}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          _StepperBtn(icon: Icons.add, onTap: onIncrement),
                        ],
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

class _MiniGreyBadge extends StatelessWidget {
  const _MiniGreyBadge(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _StepperBtn extends StatelessWidget {
  const _StepperBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Icon(icon, size: 15, color: AppColors.primaryBlack),
      ),
    );
  }
}
