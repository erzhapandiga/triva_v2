import 'package:material_ui/material_ui.dart';

import '../../data/dummy_data.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/iphone_device_graphic.dart';
import '../../widgets/page_scaffold_parts.dart';
import '../../widgets/pill_button.dart';
import '../product_detail/product_detail_screen.dart';

void openWishlistScreen(BuildContext context, TrivaStoreState appState) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => WishlistScreen(appState: appState)),
  );
}

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key, required this.appState});

  final TrivaStoreState appState;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final products = DummyData.products
              .where((product) => appState.isWishlisted(product.id))
              .toList();

          return Column(
            children: [
              TopoPageHeader(
                title: 'Wishlist Saya',
                subtitle: '${products.length} produk tersimpan',
              ),
              Expanded(
                child: products.isEmpty
                    ? _EmptyWishlist(
                        onBrowse: () {
                          appState.setTabIndex(1);
                          Navigator.of(context).pop();
                        },
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                        itemCount: products.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) => _WishlistProductCard(
                          product: products[index],
                          onOpen: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ProductDetailScreen(
                                product: products[index],
                                appState: appState,
                              ),
                            ),
                          ),
                          onRemove: () =>
                              appState.toggleWishlist(products[index].id),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyWishlist extends StatelessWidget {
  const _EmptyWishlist({required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.favorite_border_rounded,
              size: 52,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 12),
            const Text(
              'Wishlist kamu masih kosong',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              'Simpan iPhone yang kamu suka agar mudah ditemukan lagi.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: 210,
              child: PillButton(
                label: 'Jelajahi Produk',
                height: 44,
                onPressed: onBrowse,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WishlistProductCard extends StatelessWidget {
  const _WishlistProductCard({
    required this.product,
    required this.onOpen,
    required this.onRemove,
  });

  final IPhoneProduct product;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderLight),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 66,
                height: 76,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: IPhoneDeviceGraphic(
                    bodyColor: product.colorValue,
                    isPro: product.isProModel,
                    hasDynamicIsland: product.hasDynamicIsland,
                    height: 54,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${product.grade} • Battery ${product.batteryHealth}%',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      formatRupiah(product.price),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Hapus dari Wishlist',
                onPressed: onRemove,
                icon: const Icon(
                  Icons.favorite_rounded,
                  color: AppColors.badgeRed,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
