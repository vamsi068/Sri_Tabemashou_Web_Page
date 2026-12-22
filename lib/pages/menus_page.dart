import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/backend_models.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_ornaments.dart';
import '../widgets/safe_media_image.dart';
import '../widgets/tilt_card.dart';

/// 100% Supabase-backed Menus Page (reads live rows from `menu_items`).
class MenusPage extends StatefulWidget {
  const MenusPage({
    super.key,
    required this.profile,
    required this.items,
    required this.isLoading,
    required this.onAddDish,
    required this.onRefresh,
    this.searchQuery = '',
  });

  final RestaurantProfile profile;
  final List<MenuItemModel> items;
  final bool isLoading;
  final ValueChanged<MenuItemModel> onAddDish;
  final VoidCallback onRefresh;
  final String searchQuery;

  @override
  State<MenusPage> createState() => _MenusPageState();
}

class _MenusPageState extends State<MenusPage> {
  String _selectedCategory = 'All';
  bool _showAllDishes = false;
  final Set<String> _justAdded = <String>{};

  void _handleAdd(MenuItemModel dish) {
    widget.onAddDish(dish);
    setState(() => _justAdded.add(dish.id));
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() => _justAdded.remove(dish.id));
    });
  }

  List<String> get _categories {
    final cats = <String>{'All'};
    for (final d in widget.items) {
      if (d.category.isNotEmpty) cats.add(d.category);
    }
    return cats.toList();
  }

  List<MenuItemModel> get _visibleDishes {
    final q = widget.searchQuery.trim().toLowerCase();
    Iterable<MenuItemModel> list = widget.items;

    if (_selectedCategory != 'All') {
      list = list.where(
        (d) => d.category.toLowerCase() == _selectedCategory.toLowerCase(),
      );
    }

    if (q.isNotEmpty) {
      list = list.where(
        (d) =>
            d.name.toLowerCase().contains(q) ||
            d.category.toLowerCase().contains(q) ||
            d.description.toLowerCase().contains(q),
      );
    }

    final result = list.toList();
    if (_selectedCategory == 'All' && !_showAllDishes && q.isEmpty && result.length > 6) {
      return result.take(6).toList();
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 920;
    final padX = isCompact ? 18.0 : (width > 1360 ? 84.0 : 40.0);
    final dishes = _visibleDishes;

    return Container(
      width: double.infinity,
      color: AppColors.heroBg,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (!isCompact)
            Positioned(
              left: -18,
              top: 24,
              child: IgnorePointer(
                child: Text(
                  '&',
                  style: AppText.displayItalic(
                    180,
                    color: AppColors.gold.withValues(alpha: 0.08),
                  ),
                ),
              ),
            ),

          Column(
            children: [
              _buildTopHeader(isCompact, padX),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: padX),
                child: _buildCategoryBar(),
              ),
              const SizedBox(height: 22),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: padX),
                child: widget.isLoading
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 64),
                        child: CircularProgressIndicator(color: AppColors.gold),
                      )
                    : dishes.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 48),
                            child: Column(
                              children: [
                                Text(
                                  widget.items.isEmpty
                                      ? 'No dishes found in Supabase `menu_items`.'
                                      : 'No dishes match your search or category.',
                                  style: AppText.body(14.5, color: AppColors.muted),
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  onPressed: widget.onRefresh,
                                  icon: const Icon(Icons.refresh_rounded, size: 16),
                                  label: const Text('Refresh Menu'),
                                ),
                              ],
                            ),
                          )
                        : _buildDishGrid(dishes, width),
              ),
              const SizedBox(height: 28),
              Padding(
                padding: EdgeInsets.fromLTRB(padX, 0, padX, 38),
                child: _buildBottomBar(isCompact),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTopHeader(bool isCompact, double padX) {
    final leftText = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '${widget.profile.brandName}  •  MENU',
              style: AppText.body(
                11.5,
                color: AppColors.goldDark,
                weight: FontWeight.w600,
                letterSpacing: 3.0,
              ),
            ),
            const SizedBox(width: 12),
            Container(width: 44, height: 1, color: AppColors.gold.withValues(alpha: 0.6)),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Explore Our ',
              style: AppText.display(
                isCompact ? 38 : 62,
                color: AppColors.green,
                weight: FontWeight.w400,
              ),
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Text(
                  'Menu',
                  style: AppText.script(
                    isCompact ? 54 : 84,
                    color: AppColors.gold,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: -12,
                  bottom: -2,
                  child: GoldBrushUnderline(width: isCompact ? 130 : 190),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Text(
            'A harmonious selection fetched live from our kitchen backend — crafted with precision, soul and fire.',
            style: AppText.body(14, color: AppColors.body, height: 1.55),
          ),
        ),
      ],
    );

    if (isCompact) {
      return Padding(
        padding: EdgeInsets.fromLTRB(padX, 24, padX, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            leftText,
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/pages/menu_hero_sushi.png',
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ],
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 11,
          child: Padding(
            padding: EdgeInsets.fromLTRB(padX, 24, 16, 14),
            child: leftText,
          ),
        ),
        Expanded(
          flex: 9,
          child: AspectRatio(
            aspectRatio: 880 / 284,
            child: Image.asset(
              'assets/pages/menu_hero_sushi.png',
              fit: BoxFit.contain,
              alignment: Alignment.centerRight,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryBar() {
    final tabs = Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: [
        for (final cat in _categories)
          InkWell(
            onTap: () => setState(() => _selectedCategory = cat),
            borderRadius: BorderRadius.circular(999),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
              decoration: BoxDecoration(
                color: _selectedCategory == cat ? AppColors.green : AppColors.cardBg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: _selectedCategory == cat ? AppColors.green : AppColors.border,
                ),
              ),
              child: Text(
                cat,
                style: AppText.body(
                  13.5,
                  color: _selectedCategory == cat ? Colors.white : AppColors.green,
                  weight: FontWeight.w500,
                ),
              ),
            ),
          ),
      ],
    );

    final hours = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.access_time_rounded, size: 15, color: AppColors.goldDark),
        const SizedBox(width: 6),
        Text(
          [
            if (widget.profile.openHours.isNotEmpty) widget.profile.openHours,
            if (widget.profile.city.isNotEmpty) widget.profile.city,
          ].join('  •  '),
          style: AppText.body(12, color: AppColors.body, weight: FontWeight.w500),
        ),
      ],
    );

    return Wrap(
      spacing: 24,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [tabs, hours],
    );
  }

  Widget _buildDishGrid(List<MenuItemModel> dishes, double screenWidth) {
    final cols = screenWidth >= 1040 ? 3 : (screenWidth >= 660 ? 2 : 1);
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 20.0;
        final cardW = (constraints.maxWidth - spacing * (cols - 1)) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: 20,
          children: [
            for (var i = 0; i < dishes.length; i++)
              SizedBox(
                key: ValueKey(dishes[i].id),
                width: cardW,
                child: _buildDishCard(dishes[i])
                    .animate(delay: (i * 55).ms)
                    .fadeIn(duration: 420.ms)
                    .slideY(begin: 0.08, end: 0),
              ),
          ],
        );
      },
    );
  }

  Widget _buildDishCard(MenuItemModel dish) {
    final added = _justAdded.contains(dish.id);
    return TiltCard(
      radius: 18,
      builder: (context, isHovering, tiltX, tiltY) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isHovering ? AppColors.gold.withValues(alpha: 0.8) : AppColors.cardBorder,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 528 / 170,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedScale(
                        duration: const Duration(milliseconds: 240),
                        scale: isHovering ? 1.05 : 1.0,
                        child: SafeMediaImage(
                          url: dish.safeImageUrl,
                          fit: BoxFit.cover,
                        ),
                      ),
                      if (dish.badge.isNotEmpty)
                        Positioned(
                          left: 10,
                          top: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.greenDeep.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              dish.badge.toUpperCase(),
                              style: AppText.body(9.5, color: AppColors.goldLight, weight: FontWeight.w700, letterSpacing: 1.3),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              dish.name,
                              style: AppText.display(
                                18,
                                color: AppColors.green,
                                weight: FontWeight.w500,
                                height: 1.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            dish.formattedPrice,
                            style: AppText.display(
                              19,
                              color: AppColors.goldDark,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Text(
                              dish.description.isNotEmpty
                                  ? dish.description
                                  : '${dish.category} dish freshly prepared.',
                              style: AppText.body(12, color: AppColors.body, height: 1.4),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (dish.spiceLevel > 0) ...[
                                const Icon(
                                  Icons.local_fire_department_rounded,
                                  size: 13,
                                  color: Color(0xFFC0392B),
                                ),
                                const SizedBox(width: 4),
                              ],
                              Text(
                                dish.serves,
                                style: AppText.body(11, color: AppColors.muted),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: () => _handleAdd(dish),
                                borderRadius: BorderRadius.circular(999),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: added ? AppColors.gold : AppColors.green,
                                  ),
                                  child: Icon(
                                    added ? Icons.check_rounded : Icons.add_rounded,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomBar(bool isCompact) {
    final highlights = Wrap(
      spacing: 26,
      runSpacing: 14,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _bottomFeature(const GoldClocheIcon(size: 26), 'Fresh Ingredients', 'Sourced Daily'),
        _bottomFeature(const Icon(Icons.eco_outlined, size: 22, color: AppColors.gold), 'Authentic Recipes', 'Live Supabase Kitchen'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...List.generate(5, (_) => const Icon(Icons.star_rounded, size: 15, color: AppColors.gold)),
                const SizedBox(width: 6),
                Text(widget.profile.guestRating.toStringAsFixed(1), style: AppText.display(17, color: AppColors.green)),
              ],
            ),
            Text('Rated by Our Guests', style: AppText.body(11, color: AppColors.muted)),
          ],
        ),
      ],
    );

    final cta = Column(
      crossAxisAlignment: isCompact ? CrossAxisAlignment.center : CrossAxisAlignment.end,
      children: [
        if (widget.items.length > 6)
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.fromLTRB(26, 13, 14, 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
                side: BorderSide(color: AppColors.gold.withValues(alpha: 0.45)),
              ),
            ),
            onPressed: () => setState(() {
              _selectedCategory = 'All';
              _showAllDishes = !_showAllDishes;
            }),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _showAllDishes ? 'Show Top 6' : 'View Full Menu (${widget.items.length})',
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.goldLight.withValues(alpha: 0.7)),
                  ),
                  child: Icon(
                    _showAllDishes ? Icons.keyboard_arrow_up_rounded : Icons.arrow_forward_rounded,
                    size: 13,
                    color: AppColors.goldLight,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        Text(
          'Prices verified server-side  •  Please inform us of allergies',
          style: AppText.body(10.5, color: AppColors.muted),
        ),
      ],
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 18),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Wrap(
        spacing: 24,
        runSpacing: 16,
        alignment: isCompact ? WrapAlignment.center : WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [highlights, cta],
      ),
    );
  }

  Widget _bottomFeature(Widget icon, String title, String sub) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppText.body(13, color: AppColors.green, weight: FontWeight.w600, height: 1.2)),
            Text(sub, style: AppText.body(11, color: AppColors.muted, height: 1.2)),
          ],
        ),
      ],
    );
  }
}
