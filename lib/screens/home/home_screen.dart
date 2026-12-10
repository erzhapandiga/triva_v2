import 'package:material_ui/material_ui.dart';
import '../../data/dummy_data.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animations.dart';
import '../../widgets/iphone_device_graphic.dart';
import '../../widgets/product_card.dart';
import '../../widgets/topographic_header.dart';
import '../ai_advisor/ai_advisor_sheet.dart';
import '../product_detail/product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.appState});

  final TrivaStoreState appState;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  final _bannerController = PageController();
  int _activeBannerIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    _bannerController.dispose();
    super.dispose();
  }

  List<IPhoneProduct> get _featuredProducts {
    final q = widget.appState.homeSearchQuery.trim().toLowerCase();
    if (q.isEmpty) {
      return DummyData.products.take(6).toList();
    }
    return DummyData.products
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.series.toLowerCase().contains(q) ||
              p.colorName.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final products = _featuredProducts;

    return CustomScrollView(
      slivers: [
        // Dark topographic header + search bar + trust strip
        SliverToBoxAdapter(
          child: Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: CustomPaint(
                  painter: const TopographicBackgroundPainter(),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const TrivaBrandLockup(fontSize: 18),
                              const Spacer(),
                              // Gemini AI Advisor trigger pill
                              InkWell(
                                onTap: () => showAiAdvisorSheet(
                                  context,
                                  widget.appState,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.28),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.auto_awesome_rounded,
                                        color: Colors.white,
                                        size: 13,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Tanya AI',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              // Cart shortcut with live red badge
                              InkWell(
                                onTap: () => widget.appState.setTabIndex(2),
                                borderRadius: BorderRadius.circular(20),
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      const Icon(
                                        Icons.shopping_cart_outlined,
                                        color: Colors.white,
                                        size: 26,
                                      ),
                                      if (widget.appState.totalCartBadgeCount >
                                          0)
                                        Positioned(
                                          right: -5,
                                          top: -5,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 5,
                                              vertical: 1.5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.badgeRed,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              '${widget.appState.totalCartBadgeCount}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          // Pill search bar
                          TextField(
                            controller: _searchController,
                            onChanged: widget.appState.setHomeSearchQuery,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Cari iPhone....',
                              hintStyle: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13.5,
                              ),
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: AppColors.primaryBlack,
                                size: 22,
                              ),
                              suffixIcon:
                                  widget.appState.homeSearchQuery.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(
                                            Icons.close_rounded,
                                            size: 18,
                                            color: AppColors.textSecondary,
                                          ),
                                          onPressed: () {
                                            _searchController.clear();
                                            widget.appState
                                                .setHomeSearchQuery('');
                                          },
                                        )
                                      : null,
                              filled: true,
                              fillColor: AppColors.inputFill,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 12),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Horizontal trust banner strip
              Container(
                width: double.infinity,
                color: AppColors.primaryBlack,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: const SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Icon(Icons.verified_rounded,
                          color: Colors.white, size: 13),
                      SizedBox(width: 5),
                      Text(
                        '100% Original',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '  •  ',
                        style: TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                      Text(
                        'Bayar via Midtrans',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '  •  ',
                        style: TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                      Text(
                        'Gratis 30 Hari Pengembalian',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Interactive Promo Banner Carousel
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              children: [
                SizedBox(
                  height: 158,
                  child: PageView.builder(
                    controller: _bannerController,
                    itemCount: DummyData.promoBanners.length,
                    onPageChanged: (idx) =>
                        setState(() => _activeBannerIndex = idx),
                    itemBuilder: (_, index) {
                      final banner = DummyData.promoBanners[index];
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: AppTheme.cardShadow,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: CustomPaint(
                            painter: const TopographicBackgroundPainter(
                              lineOpacity: 0.10,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          banner.badgeText,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 1.0,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          banner.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 17,
                                            fontWeight: FontWeight.w800,
                                            height: 1.15,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          banner.subtitle,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 10.5,
                                            height: 1.3,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        InkWell(
                                          onTap: () =>
                                              widget.appState.openCategory(
                                            banner.targetCategory,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              banner.ctaLabel,
                                              style: const TextStyle(
                                                color: AppColors.primaryBlack,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IPhoneDeviceGraphic(
                                    bodyColor: banner.deviceColor,
                                    isPro: true,
                                    hasDynamicIsland: true,
                                    height: 112,
                                    showDualView: true,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    DummyData.promoBanners.length,
                    (idx) => AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: _activeBannerIndex == idx ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _activeBannerIndex == idx
                            ? AppColors.primaryBlack
                            : AppColors.silverMid,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // 2x5 Circular Category Grid
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: DummyData.homeCategories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 12,
                crossAxisSpacing: 8,
                childAspectRatio: 0.78,
              ),
              itemBuilder: (_, index) {
                final cat = DummyData.homeCategories[index];
                return PressableScale(
                  onTap: () => widget.appState.openCategory(cat.filterKey),
                  scale: 0.9,
                  child: Column(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                          boxShadow: AppTheme.cardShadow,
                          border: Border.all(
                            color: AppColors.borderLight,
                            width: 0.8,
                          ),
                        ),
                        child: Center(
                          child: IPhoneDeviceGraphic(
                            bodyColor: cat.previewColor,
                            isPro: cat.isPro,
                            hasDynamicIsland: cat.hasDynamicIsland,
                            height: 30,
                            showDualView: false,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        cat.label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 9.8,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),

        // Produk Unggulan Header
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Produk Unggulan',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                GestureDetector(
                  onTap: () => widget.appState.openCategory('Semua'),
                  child: const Text(
                    'Lihat semua',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF5C5CE0),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // 2-Column Product Grid
        if (products.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 40, horizontal: 24),
              child: Center(
                child: Text(
                  'Tidak ada iPhone yang cocok dengan pencarianmu.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 84),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final product = products[index];
                  final heroTag = 'home-${product.id}';
                  return FadeSlideIn(
                    key: ValueKey('home-card-${product.id}'),
                    delay: Duration(milliseconds: 60 * (index % 6)),
                    child: ProductCard(
                    product: product,
                    heroTag: heroTag,
                    isWishlisted: widget.appState.isWishlisted(product.id),
                    onWishlistTap: () =>
                        widget.appState.toggleWishlist(product.id),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ProductDetailScreen(
                            product: product,
                            appState: widget.appState,
                            heroTag: heroTag,
                          ),
                        ),
                      );
                    },
                  ),
                  );
                },
                childCount: products.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.67,
              ),
            ),
          ),
      ],
    );
  }
}
