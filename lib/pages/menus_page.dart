import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../data/site_data.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_ornaments.dart';
import '../widgets/tilt_card.dart';

/// Pin-to-pin Menus page matching the uploaded Menus mockup:
/// Top editorial header + floating chopsticks sushi artwork,
/// Japanese / Thai / Indo-Chinese tabs, 3x2 dish card grid with (+) cart action,
/// and bottom highlights bar + "View Full Menu" toggle.
class MenusPage extends StatefulWidget {
  const MenusPage({
    super.key,
    required this.onAddDish,
    this.searchQuery = '',
  });

  final ValueChanged<ShowcaseDish> onAddDish;
  final String searchQuery;

  @override
  State<MenusPage> createState() => _MenusPageState();
}

class _MenusPageState extends State<MenusPage> {
  String? _selectedCuisine; // null = show all 6 signature dishes (or all 9 if expanded)
  bool _showAllDishes = false;
  final Set<String> _justAdded = <String>{};

  void _handleAdd(ShowcaseDish dish) {
    widget.onAddDish(dish);
    setState(() => _justAdded.add(dish.id));
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() => _justAdded.remove(dish.id));
    });
  }

  List<ShowcaseDish> get _visibleDishes {
    final q = widget.searchQuery.trim().toLowerCase();
    Iterable<ShowcaseDish> list = showcaseDishes;

    if (_selectedCuisine != null) {
      list = list.where((d) => d.category == _selectedCuisine);
    } else if (!_showAllDishes && q.isEmpty) {
      list = list.where((d) => d.isPrimaryGrid);
    }

    if (q.isNotEmpty) {
      list = list.where(
        (d) =>
            d.name.toLowerCase().contains(q) ||
            d.category.toLowerCase().contains(q) ||
            d.desc.toLowerCase().contains(q),
      );
    }
    return list.toList();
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
              // Top Split: Editorial Menu Heading + Floating Chopsticks Sushi Visual
              _buildTopHeader(isCompact, padX),

              // Cuisine Tabs Bar (Japanese | Thai | Indo-Chinese) + Hours
              Padding(
                padding: EdgeInsets.symmetric(horizontal: padX),
                child: _buildCuisineBar(isCompact),
              ),
              const SizedBox(height: 22),

              // 3x2 Dish Card Grid
              Padding(
                padding: EdgeInsets.symmetric(horizontal: padX),
                child: _buildDishGrid(dishes, width),
              ),
              const SizedBox(height: 28),

              // Bottom Feature Highlights + "View Full Menu" CTA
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
              'SRI TABEMASHOU  •  MENU',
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
            'A harmonious selection across three great cuisines — crafted with precision, soul and fire, served with grace.',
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

  Widget _buildCuisineBar(bool isCompact) {
    final tabs = Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: [
        _cuisineTab('Japanese', Icons.spa_outlined, activeByDefault: _selectedCuisine == null),
        _cuisineTab('Thai', Icons.eco_outlined),
        _cuisineTab('Indo-Chinese', Icons.local_fire_department_outlined),
      ],
    );

    final hours = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.access_time_rounded, size: 15, color: AppColors.goldDark),
        const SizedBox(width: 6),
        Text(
          'Served Daily 11 AM – 11 PM  •  Vijayawada, Andhra Pradesh',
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

  Widget _cuisineTab(String label, IconData icon, {bool activeByDefault = false}) {
    final selected = _selectedCuisine == label || activeByDefault;
    return InkWell(
      onTap: () => setState(() {
        _selectedCuisine = (_selectedCuisine == label) ? null : label;
      }),
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 11),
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
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: selected ? AppColors.goldLight : AppColors.goldDark),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppText.body(
                13.5,
                color: selected ? Colors.white : AppColors.green,
                weight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDishGrid(List<ShowcaseDish> dishes, double screenWidth) {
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

  Widget _buildDishCard(ShowcaseDish dish) {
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
                // Wide top dish photo (matching Menus mockup's ~3.5:1 photo strip)
                AspectRatio(
                  aspectRatio: 528 / 156,
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 240),
                    scale: isHovering ? 1.05 : 1.0,
                    child: Image.asset(
                      dish.imageAsset,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.high,
                    ),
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
                            '₹${dish.price}',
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
                              dish.desc,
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
        _bottomFeature(const Icon(Icons.eco_outlined, size: 22, color: AppColors.gold), 'Authentic Recipes', 'Japanese • Thai • Indo-Chinese'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...List.generate(5, (_) => const Icon(Icons.star_rounded, size: 15, color: AppColors.gold)),
                const SizedBox(width: 6),
                Text('4.9', style: AppText.display(17, color: AppColors.green)),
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
            _selectedCuisine = null;
            _showAllDishes = !_showAllDishes;
          }),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _showAllDishes ? 'Show Signature 6' : 'View Full Menu',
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
          'Prices subject to GST  •  Please inform us of allergies',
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
