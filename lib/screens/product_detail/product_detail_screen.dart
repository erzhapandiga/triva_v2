import 'package:material_ui/material_ui.dart';

import '../../models/product.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/iphone_device_graphic.dart';
import '../../widgets/pill_button.dart';
import '../ai_advisor/ai_advisor_sheet.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.appState,
    this.heroTag,
  });

  final IPhoneProduct product;
  final TrivaStoreState appState;
  final String? heroTag;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late String _selectedStorage;
  late IPhoneColorOption _selectedColor;

  @override
  void initState() {
    super.initState();
    _selectedStorage = widget.product.defaultStorage;
    _selectedColor = widget.product.availableColors.first;
  }

  int get _adjustedPrice {
    final idx = widget.product.storageOptions.indexOf(_selectedStorage);
    if (idx <= 0) return widget.product.price;
    return widget.product.price + (idx * 900000);
  }

  void _addToCart({bool goToCart = false}) {
    widget.appState.addToCart(
      widget.product,
      storage: _selectedStorage,
      colorName: _selectedColor.name,
      color: _selectedColor.color,
    );

    if (goToCart) {
      widget.appState.setTabIndex(2);
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${widget.product.series} $_selectedStorage (${_selectedColor.name}) ditambahkan ke Keranjang',
        ),
        backgroundColor: AppColors.primaryBlack,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final isWishlisted = widget.appState.isWishlisted(widget.product.id);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppColors.textPrimary,
                size: 20,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              widget.product.series,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                tooltip: 'Tanya AI tentang unit ini',
                icon: const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.primaryBlack,
                ),
                onPressed: () => showAiAdvisorSheet(
                  context,
                  widget.appState,
                  initialPrompt:
                      'Jelaskan kelebihan ${widget.product.name} (Battery ${widget.product.batteryHealth}%, ${widget.product.grade}) dan bandingkan dengan alternatif terdekat di TRIVASTORE.',
                ),
              ),
              IconButton(
                icon: Icon(
                  isWishlisted ? Icons.favorite : Icons.favorite_border,
                  color: isWishlisted
                      ? AppColors.badgeRed
                      : AppColors.textPrimary,
                ),
                onPressed: () =>
                    widget.appState.toggleWishlist(widget.product.id),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Device Showcase Card
                Container(
                  width: double.infinity,
                  height: 245,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: AppTheme.cardShadow,
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Hero(
                          tag: widget.heroTag ?? 'detail-${widget.product.id}',
                          child: IPhoneDeviceGraphic(
                            bodyColor: _selectedColor.color,
                            isPro: widget.product.isProModel,
                            hasDynamicIsland: widget.product.hasDynamicIsland,
                            height: 185,
                            showDualView: true,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 14,
                        left: 14,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlack,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            widget.product.grade,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Title & Price
                Text(
                  '${widget.product.series} $_selectedStorage ${_selectedColor.name}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final price = Text(
                      formatRupiah(_adjustedPrice),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primaryBlack,
                      ),
                    );
                    final rating = Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: AppColors.starAmber,
                          size: 18,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${widget.product.rating} • ${widget.product.soldLabel}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    );

                    if (constraints.maxWidth < 380) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [price, const SizedBox(height: 2), rating],
                      );
                    }

                    return Row(children: [price, const Spacer(), rating]);
                  },
                ),
                const SizedBox(height: 12),
                // Condition Pills
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _SpecPill(
                      icon: Icons.battery_charging_full_rounded,
                      label: 'Battery Health ${widget.product.batteryHealth}%',
                    ),
                    _SpecPill(
                      icon: Icons.verified_user_outlined,
                      label: '${widget.product.grade} • 32 Titik QC',
                    ),
                    const _SpecPill(
                      icon: Icons.local_shipping_outlined,
                      label: 'Ongkir & Lacak Resi',
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                // Storage Selection
                const Text(
                  'Kapasitas Penyimpanan',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  children: widget.product.storageOptions.map((storage) {
                    final selected = _selectedStorage == storage;
                    return ChoiceChip(
                      label: Text(storage),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: AppColors.primaryBlack,
                      backgroundColor: AppColors.inputFill,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                        side: BorderSide.none,
                      ),
                      onSelected: (_) =>
                          setState(() => _selectedStorage = storage),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                // Color Selection
                Text(
                  'Warna Unit: ${_selectedColor.name}',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  children: widget.product.availableColors.map((opt) {
                    final selected = _selectedColor.name == opt.name;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedColor = opt),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primaryBlack
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: selected
                                ? AppColors.primaryBlack
                                : AppColors.borderLight,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: opt.color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.2,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              opt.name,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                // Short Device Condition Specs Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: AppTheme.cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Spesifikasi & Kondisi Unit',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _SpecRow(label: 'Chipset', value: widget.product.chipset),
                      _SpecRow(
                        label: 'Layar',
                        value: widget.product.displaySize,
                      ),
                      _SpecRow(
                        label: 'Kamera',
                        value: widget.product.cameraSummary,
                      ),
                      const Divider(height: 18, color: AppColors.borderLight),
                      Text(
                        widget.product.conditionNote,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isCompact = constraints.maxWidth < 380;
                  return Row(
                    children: [
                      Expanded(
                        flex: isCompact ? 5 : 1,
                        child: PillButton(
                          label: isCompact ? 'Tambah' : 'Tambah ke Keranjang',
                          isOutlined: true,
                          height: 48,
                          fontSize: isCompact ? 13 : 15,
                          onPressed: () => _addToCart(goToCart: false),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: isCompact ? 4 : 1,
                        child: PillButton(
                          label: isCompact ? 'Beli' : 'Beli Sekarang',
                          height: 48,
                          fontSize: isCompact ? 13 : 15,
                          onPressed: () => _addToCart(goToCart: true),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SpecPill extends StatelessWidget {
  const _SpecPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primaryBlack),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              softWrap: true,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  const _SpecRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 78,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
