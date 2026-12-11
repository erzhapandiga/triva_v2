import 'package:material_ui/material_ui.dart';

import '../../data/dummy_data.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/product_card.dart';
import '../../widgets/topographic_header.dart';
import '../ai_advisor/ai_advisor_sheet.dart';
import '../product_detail/product_detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.appState});

  final TrivaStoreState appState;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _searchController = TextEditingController();

  static const List<String> _sortOptions = [
    'Terbaru',
    'Harga Terendah',
    'Harga Tertinggi',
    'Rating Tertinggi',
  ];

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.appState.catalogSearchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<IPhoneProduct> get _filteredProducts {
    final category = widget.appState.selectedCategory;
    final q = widget.appState.catalogSearchQuery.trim().toLowerCase();
    final sort = widget.appState.catalogSortOption;

    final list = DummyData.products.where((p) {
      final matchesCategory =
          category == 'Semua' ||
          p.series.toLowerCase().contains(category.toLowerCase()) ||
          p.name.toLowerCase().contains(category.toLowerCase());

      final matchesSearch =
          q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.series.toLowerCase().contains(q) ||
          p.colorName.toLowerCase().contains(q);

      return matchesCategory && matchesSearch;
    }).toList();

    switch (sort) {
      case 'Harga Terendah':
        list.sort((a, b) => a.price.compareTo(b.price));
      case 'Harga Tertinggi':
        list.sort((a, b) => b.price.compareTo(a.price));
      case 'Rating Tertinggi':
        list.sort((a, b) => b.rating.compareTo(a.rating));
      default:
        break;
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final products = _filteredProducts;
    final activeCategory = widget.appState.selectedCategory;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: TopographicWaveHeader(
            height: 154,
            waveDepth: 36,
            ribbonThickness: 32,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const TrivaBrandLockup(fontSize: 21),
                    InkWell(
                      onTap: () => showAiAdvisorSheet(context, widget.appState),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.28),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_awesome_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'AI Finder',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 2, 18, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'KATEGORI',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                    decoration: TextDecoration.underline,
                    decorationThickness: 2.2,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Temukan iPhone favoritmu',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                // Outlined pill search bar matching mockup
                Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.inputFill,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: AppColors.primaryBlack.withValues(alpha: 0.7),
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 14),
                      const Icon(
                        Icons.search_rounded,
                        color: AppColors.textSecondary,
                        size: 21,
                      ),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: widget.appState.setCatalogSearchQuery,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textPrimary,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Cari iPhone....',
                            hintStyle: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13.5,
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 11,
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      if (widget.appState.catalogSearchQuery.isNotEmpty)
                        IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            widget.appState.setCatalogSearchQuery('');
                          },
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Horizontally scrollable filter chips (white elevated pills + black active pill)
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    scrollDirection: Axis.horizontal,
                    itemCount: DummyData.catalogFilterChips.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, index) {
                      final chip = DummyData.catalogFilterChips[index];
                      final isSelected = activeCategory == chip;

                      return GestureDetector(
                        onTap: () => widget.appState.setSelectedCategory(chip),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primaryBlack
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: AppTheme.cardShadow,
                          ),
                          child: Center(
                            child: Text(
                              chip,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${products.length} produk',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'Urutkan produk',
                      initialValue: widget.appState.catalogSortOption,
                      onSelected: widget.appState.setCatalogSortOption,
                      itemBuilder: (context) => _sortOptions
                          .map(
                            (option) => PopupMenuItem<String>(
                              value: option,
                              child: Row(
                                children: [
                                  if (option ==
                                      widget.appState.catalogSortOption)
                                    const Icon(
                                      Icons.check_rounded,
                                      size: 18,
                                      color: AppColors.primaryBlack,
                                    )
                                  else
                                    const SizedBox(width: 18),
                                  const SizedBox(width: 8),
                                  Text(option),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.swap_vert_rounded,
                              size: 17,
                              color: AppColors.textPrimary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              widget.appState.catalogSortOption,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: AppColors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (products.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
              child: Column(
                children: [
                  const Icon(
                    Icons.phone_iphone_rounded,
                    size: 42,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Unit tidak ditemukan pada filter ini.',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      _searchController.clear();
                      widget.appState.setCatalogSearchQuery('');
                      widget.appState.setSelectedCategory('Semua');
                    },
                    child: const Text(
                      'Reset Filter',
                      style: TextStyle(
                        color: AppColors.primaryBlack,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate((context, index) {
                final product = products[index];
                final heroTag = 'catalog-${product.id}';
                return ProductCard(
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
                );
              }, childCount: products.length),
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
