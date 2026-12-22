import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../data/menu_data.dart';
import '../theme/app_theme.dart';
import 'brand_ornaments.dart';
import 'tilt_card.dart';

/// Pin-to-pin 3D Menu UI matching Mockup 2 with 5-card desktop row,
/// protruding Bestseller seal, 3D hover tilt, and Z-lifted floating dishes.
class MenuSection extends StatefulWidget {
  const MenuSection({
    super.key,
    required this.onAddToCart,
    required this.cartCount,
    this.searchQuery = '',
  });

  final ValueChanged<MenuItem> onAddToCart;
  final int cartCount;
  final String searchQuery;

  @override
  State<MenuSection> createState() => _MenuSectionState();
}

class _MenuSectionState extends State<MenuSection> {
  String _selectedFilter = 'All';
  bool _showAllItems = false;
  final Set<String> _favorites = <String>{};
  final Set<String> _recentlyAdded = <String>{};

  // Exact filter pills from Mockup 2
  static const _filters = <String>[
    'All',
    'Sushi',
    'Ramen',
    'Momos',
    'Noodles',
    'Biryani',
  ];

  void _handleAdd(MenuItem item) {
    widget.onAddToCart(item);
    setState(() => _recentlyAdded.add(item.id));
    Future<void>.delayed(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      setState(() => _recentlyAdded.remove(item.id));
    });
  }

  List<MenuItem> get _filteredItems {
    final q = widget.searchQuery.trim().toLowerCase();
    Iterable<MenuItem> list = menuItems;

    if (_selectedFilter != 'All') {
      list = list.where(
        (m) =>
            m.filterKey.toLowerCase() == _selectedFilter.toLowerCase() ||
            m.category.toLowerCase() == _selectedFilter.toLowerCase(),
      );
    } else if (!_showAllItems && q.isEmpty) {
      // Initial view matches Mockup 2's exact 5-across house favourites
      list = list.where((m) => m.isHouseFavourite);
    }

    if (q.isNotEmpty) {
      list = list.where(
        (m) =>
            m.name.toLowerCase().contains(q) ||
            m.shortTitle.toLowerCase().contains(q) ||
            m.category.toLowerCase().contains(q) ||
            m.desc.toLowerCase().contains(q),
      );
    }
    return list.toList();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 920;
    final horizontalPad = isCompact ? 18.0 : (width > 1360 ? 48.0 : 28.0);
    final items = _filteredItems;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFEF7EF),
            AppColors.cream,
          ],
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPad,
        vertical: isCompact ? 42 : 58,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Faint botanical line-art leaves on top-left & top-right (Mockup 2)
          const Positioned(
            left: -24,
            top: -12,
            child: BotanicalCornerAccent(size: 165, opacity: 0.18),
          ),
          const Positioned(
            right: -24,
            top: -12,
            child: BotanicalCornerAccent(flipX: true, size: 175, opacity: 0.18),
          ),

          Column(
            children: [
              // Centered eyebrow flanked by gold botanical sprigs
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const GoldSprig(size: 26),
                  const SizedBox(width: 10),
                  Text(
                    '—  OUR SIGNATURE  —',
                    style: AppText.body(
                      11.5,
                      color: AppColors.goldDark,
                      weight: FontWeight.w600,
                      letterSpacing: 3.2,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const GoldSprig(flip: true, size: 26),
                ],
              ),
              const SizedBox(height: 10),

              // Monumental "Explore Our Menu" with emerald script & gold swoosh
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Explore Our ',
                    style: AppText.display(
                      isCompact ? 38 : 64,
                      color: AppColors.green,
                      weight: FontWeight.w400,
                    ),
                  ),
                  Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.bottomCenter,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Menu',
                          style: AppText.script(
                            isCompact ? 56 : 84,
                            color: AppColors.green,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -2,
                        child: GoldBrushUnderline(width: isCompact ? 135 : 195),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Subheader + Chef note + Pill filter bar matching Mockup 2
              _buildSubheaderAndFilters(isCompact),
              const SizedBox(height: 36),

              // 5-Card 3D Tilt Grid
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Text(
                    'No dishes match your filter right now.',
                    style: AppText.body(15, color: AppColors.muted),
                  ),
                )
              else
                _buildResponsiveGrid(items, width),

              const SizedBox(height: 38),

              // Bottom centered "View Full Menu →" editorial divider (Mockup 2)
              if (_selectedFilter == 'All' && widget.searchQuery.trim().isEmpty)
                _buildViewFullMenuBar(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSubheaderAndFilters(bool isCompact) {
    final subtitle = Text(
      'Handcrafted flavours from across Asia,\nmade fresh with premium ingredients.',
      style: AppText.body(
        isCompact ? 13.5 : 14.5,
        color: AppColors.body,
        height: 1.55,
      ),
      textAlign: TextAlign.center,
    );

    final chefNote = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Five house favourites, curated\ndaily by Chef Kenji & Team',
          style: AppText.body(11.5, color: AppColors.body, height: 1.4),
          textAlign: TextAlign.right,
        ),
        const SizedBox(width: 8),
        const GoldSprig(size: 20),
      ],
    );

    final chips = Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: isCompact ? WrapAlignment.center : WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final f in _filters)
          _FilterPill(
            label: f,
            selected: _selectedFilter == f,
            onTap: () => setState(() => _selectedFilter = f),
          ),
        InkWell(
          onTap: () => setState(() {
            _selectedFilter = 'All';
            _showAllItems = !_showAllItems;
          }),
          borderRadius: BorderRadius.circular(999),
          child: Tooltip(
            message: _showAllItems ? 'Show 5 House Favourites' : 'Show Full Menu',
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: _showAllItems ? AppColors.green : AppColors.cardBg,
                shape: BoxShape.circle,
                border: Border.all(
                  color: _showAllItems ? AppColors.green : AppColors.border,
                ),
              ),
              child: Icon(
                Icons.tune_rounded,
                size: 16,
                color: _showAllItems ? Colors.white : AppColors.green,
              ),
            ),
          ),
        ),
      ],
    );

    if (isCompact) {
      return Column(
        children: [
          subtitle,
          const SizedBox(height: 18),
          chips,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Expanded(flex: 2, child: SizedBox()),
        Expanded(flex: 4, child: Center(child: subtitle)),
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              chefNote,
              const SizedBox(height: 14),
              chips,
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResponsiveGrid(List<MenuItem> items, double screenWidth) {
    final cols = screenWidth >= 1140
        ? 5
        : screenWidth >= 860
            ? 3
            : screenWidth >= 560
                ? 2
                : 1;

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 16.0;
        final cardWidth =
            (constraints.maxWidth - spacing * (cols - 1)) / cols;

        return Wrap(
          spacing: spacing,
          runSpacing: 26,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < items.length; i++)
              SizedBox(
                key: ValueKey(items[i].id),
                width: cardWidth.clamp(210.0, 315.0),
                child: _MenuDishCard(
                  item: items[i],
                  isFavorite: _favorites.contains(items[i].id),
                  wasJustAdded: _recentlyAdded.contains(items[i].id),
                  onToggleFavorite: () => setState(() {
                    if (!_favorites.add(items[i].id)) {
                      _favorites.remove(items[i].id);
                    }
                  }),
                  onAddToCart: () => _handleAdd(items[i]),
                )
                    .animate(delay: (i * 70).ms)
                    .fadeIn(duration: 500.ms)
                    .slideY(begin: 0.12, end: 0),
              ),
          ],
        );
      },
    );
  }

  Widget _buildViewFullMenuBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Container(
            height: 1,
            margin: const EdgeInsets.only(right: 24),
            color: AppColors.border,
          ),
        ),
        InkWell(
          onTap: () => setState(() => _showAllItems = !_showAllItems),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.only(bottom: 3),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: AppColors.gold, width: 1.2),
                    ),
                  ),
                  child: Text(
                    _showAllItems ? 'Show House Favourites' : 'View Full Menu',
                    style: AppText.body(
                      14,
                      color: AppColors.green,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  _showAllItems
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.arrow_forward_rounded,
                  size: 18,
                  color: AppColors.goldDark,
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            margin: const EdgeInsets.only(left: 24),
            color: AppColors.border,
          ),
        ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.green : AppColors.cardBg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.green : AppColors.border,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.green.withValues(alpha: 0.20),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: AppText.body(
            12.5,
            color: selected ? Colors.white : AppColors.green,
            weight: selected ? FontWeight.w600 : FontWeight.w500,
            height: 1.1,
          ),
        ),
      ),
    );
  }
}

/// Pin-to-pin Mockup 2 Dish Card with 3D mouse tilt, protruding Bestseller seal,
/// seamless ivory dish surface, and Z-lifted hover animation.
class _MenuDishCard extends StatelessWidget {
  const _MenuDishCard({
    required this.item,
    required this.isFavorite,
    required this.wasJustAdded,
    required this.onToggleFavorite,
    required this.onAddToCart,
  });

  final MenuItem item;
  final bool isFavorite;
  final bool wasJustAdded;
  final VoidCallback onToggleFavorite;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    return TiltCard(
      radius: 24,
      builder: (context, isHovering, tiltX, tiltY) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isHovering
                      ? AppColors.gold.withValues(alpha: 0.75)
                      : AppColors.cardBorder,
                  width: isHovering ? 1.3 : 1.0,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(23),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Studio dish photo that lifts forward in 3D space on hover
                    AspectRatio(
                      aspectRatio: 0.84,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            curve: Curves.easeOutCubic,
                            transformAlignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..translateByDouble(
                                isHovering ? tiltX * 16.0 : 0.0,
                                isHovering ? -8.0 + tiltY * 10.0 : 0.0,
                                0.0,
                                1.0,
                              )
                              ..rotateZ(isHovering ? -0.025 : 0.0)
                              ..scaleByDouble(
                                isHovering ? 1.065 : 1.0,
                                isHovering ? 1.065 : 1.0,
                                1.0,
                                1.0,
                              ),
                            child: Image.asset(
                              item.imageAsset,
                              fit: BoxFit.cover,
                              filterQuality: FilterQuality.high,
                            ),
                          ),

                          // Soft bottom blend into exact card ivory #FCF9F2
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            height: 30,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    AppColors.cardBg.withValues(alpha: 0.0),
                                    AppColors.cardBg,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Card typography & action row (Mockup 2)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      child: Column(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            transform: Matrix4.identity()
                              ..translateByDouble(
                                0.0,
                                isHovering ? -2.0 : 0.0,
                                0.0,
                                1.0,
                              ),
                            child: Text(
                              item.shortTitle,
                              style: AppText.display(
                                28,
                                color: AppColors.green,
                                weight: FontWeight.w500,
                                height: 1.1,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const GoldDiamondDivider(width: 112),
                          const SizedBox(height: 10),

                          SizedBox(
                            height: 38,
                            child: Text(
                              item.desc,
                              style: AppText.body(
                                12,
                                color: AppColors.body,
                                height: 1.45,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Rating + Price row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 15,
                                    color: Color(0xFFD8A638),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    item.rating.toStringAsFixed(1),
                                    style: AppText.body(
                                      12.5,
                                      color: AppColors.ink,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    '(${item.reviews})',
                                    style: AppText.body(
                                      11,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '₹${item.price}',
                                style: AppText.display(
                                  20,
                                  color: AppColors.green,
                                  weight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Add to Cart (+) pill + Favorite Heart circle
                          Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: onAddToCart,
                                  borderRadius: BorderRadius.circular(999),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    height: 40,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: wasJustAdded
                                          ? AppColors.gold
                                          : AppColors.green,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            wasJustAdded
                                                ? 'Added ✓'
                                                : 'Add to Cart',
                                            style: AppText.body(
                                              12.5,
                                              color: wasJustAdded
                                                  ? AppColors.green
                                                  : Colors.white,
                                              weight: FontWeight.w600,
                                            ),
                                          ),
                                          if (!wasJustAdded) ...[
                                            const SizedBox(width: 6),
                                            Container(
                                              width: 18,
                                              height: 18,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: AppColors.goldLight
                                                      .withValues(alpha: 0.75),
                                                  width: 1,
                                                ),
                                              ),
                                              child: const Icon(
                                                Icons.add_rounded,
                                                size: 12,
                                                color: AppColors.goldLight,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: onToggleFavorite,
                                borderRadius: BorderRadius.circular(999),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isFavorite
                                        ? const Color(0xFFFFF0F0)
                                        : AppColors.cream,
                                    border: Border.all(
                                      color: isFavorite
                                          ? const Color(0xFFD65A5A)
                                          : AppColors.border,
                                    ),
                                  ),
                                  child: Icon(
                                    isFavorite
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    size: 17,
                                    color: isFavorite
                                        ? const Color(0xFFC94A4A)
                                        : AppColors.body,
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
              ),
            ),

            // Protruding circular "Bestseller" seal on Card 1 (pin-to-pin Mockup 2!)
            if (item.isBestseller)
              Positioned(
                left: 12,
                top: -12,
                child: IgnorePointer(
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.cardBg,
                      border: Border.all(
                        color: AppColors.border,
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.45),
                          width: 0.9,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.eco_outlined,
                            size: 15,
                            color: AppColors.gold,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Bestseller',
                            style: AppText.body(
                              9.5,
                              color: AppColors.green,
                              weight: FontWeight.w600,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
