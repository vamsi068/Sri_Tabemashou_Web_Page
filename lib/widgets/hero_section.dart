import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import 'brand_ornaments.dart';
import 'hero_food_animation.dart';

/// Pin-to-pin Sri Tabemashou Hero section with the live 3-dish
/// Drop-Build Food Video Animation in the right-hand visual slot.
class HeroSection extends StatelessWidget {
  const HeroSection({
    super.key,
    required this.onExploreMenu,
    required this.onBookTable,
  });

  final VoidCallback onExploreMenu;
  final VoidCallback onBookTable;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 960;
    final leftPad = isCompact ? 20.0 : (width > 1360 ? 78.0 : 44.0);

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFF6F0E4),
            AppColors.heroBg,
            AppColors.heroBg,
          ],
          stops: [0.0, 0.45, 1.0],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Soft botanical sprig top-left matching Mockup 1
          const Positioned(
            left: -14,
            top: 6,
            child: BotanicalCornerAccent(size: 170, opacity: 0.25),
          ),

          // Faint oversized "&" editorial watermark on far left margin
          if (!isCompact)
            Positioned(
              left: -16,
              top: 185,
              child: IgnorePointer(
                child: Text(
                  '&',
                  style: AppText.displayItalic(
                    220,
                    color: AppColors.gold.withValues(alpha: 0.09),
                    weight: FontWeight.w400,
                  ),
                ),
              ),
            ),

          if (isCompact)
            Padding(
              padding: EdgeInsets.fromLTRB(leftPad, 28, leftPad, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLeftColumn(isCompact: true),
                  const SizedBox(height: 24),
                  const HeroFoodAnimation(isCompact: true),
                ],
              ),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 9,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(leftPad, 34, 8, 34),
                    child: _buildLeftColumn(isCompact: false),
                  ),
                ),
                const Expanded(
                  flex: 12,
                  child: HeroFoodAnimation(isCompact: false),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildLeftColumn({required bool isCompact}) {
    final headlineSize = isCompact ? 44.0 : 68.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(width: 28, height: 1.2, color: AppColors.gold),
        const SizedBox(height: 12),

        Text(
          'JAPANESE  •  THAI  •  INDO-CHINESE',
          style: AppText.body(
            isCompact ? 10.5 : 11.5,
            color: AppColors.goldDark,
            weight: FontWeight.w600,
            letterSpacing: 3.3,
          ),
        ),
        const SizedBox(height: 16),

        // Monumental 3-line display headline matching Mockup 1
        Text(
          'Where Three',
          style: AppText.display(
            headlineSize,
            color: AppColors.green,
            weight: FontWeight.w400,
            height: 1.0,
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Text(
              'Cuisines',
              style: AppText.displayItalic(
                headlineSize + 4,
                color: AppColors.gold,
                weight: FontWeight.w400,
                height: 0.98,
              ),
            ),
            Positioned(
              left: 6,
              right: -32,
              bottom: -4,
              child: GoldBrushUnderline(width: isCompact ? 200 : 290),
            ),
          ],
        ),
        const SizedBox(height: 4),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Become ',
                style: AppText.display(
                  headlineSize,
                  color: AppColors.green,
                  weight: FontWeight.w400,
                  height: 1.02,
                ),
              ),
              TextSpan(
                text: 'One',
                style: AppText.displayItalic(
                  headlineSize + 4,
                  color: AppColors.green,
                  weight: FontWeight.w400,
                  height: 1.02,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Text(
            'An exquisite journey through Japanese precision, Thai soul and Indo-Chinese fire — crafted into unforgettable flavour, plated with grace.',
            style: AppText.body(
              isCompact ? 14 : 15,
              color: AppColors.body,
              height: 1.65,
            ),
          ),
        ),
        const SizedBox(height: 28),

        // Dual CTA Row matching Mockup 1
        Wrap(
          spacing: 24,
          runSpacing: 14,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _PrimaryHeroButton(
              label: 'Explore Our Menu',
              onTap: onExploreMenu,
            ),
            InkWell(
              onTap: onBookTable,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.only(bottom: 3),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: AppColors.gold, width: 1.1),
                        ),
                      ),
                      child: Text(
                        'Book a Private Experience',
                        style: AppText.body(
                          13.5,
                          color: AppColors.green,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: AppColors.goldDark,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 34),

        // 3-Column Editorial Stats Bar (Mockup 1)
        _buildStatsBar(),
        const SizedBox(height: 20),

        // Open Daily | Vijayawada metadata strip
        Wrap(
          spacing: 16,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  size: 15,
                  color: AppColors.goldDark,
                ),
                const SizedBox(width: 7),
                Text(
                  'Open Daily  11 AM – 11 PM',
                  style: AppText.body(
                    12.5,
                    color: AppColors.green,
                    weight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            if (!isCompact)
              Container(width: 1, height: 14, color: AppColors.border),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 15,
                  color: AppColors.goldDark,
                ),
                const SizedBox(width: 5),
                Text(
                  'Vijayawada, Andhra Pradesh',
                  style: AppText.body(
                    12.5,
                    color: AppColors.green,
                    weight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.06, end: 0);
  }

  Widget _buildStatsBar() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 470),
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.border, width: 1),
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _statCol(
                icon: const GoldClocheIcon(size: 28),
                title: 'Fine Dining',
                subtitle: 'Authentic & Contemporary',
              ),
            ),
            Container(width: 1, color: AppColors.border),
            Expanded(
              child: _statCol(
                icon: const Icon(
                  Icons.eco_outlined,
                  size: 22,
                  color: AppColors.gold,
                ),
                title: 'Fresh Ingredients',
                subtitle: 'Sourced Daily',
              ),
            ),
            Container(width: 1, color: AppColors.border),
            Expanded(
              child: _statCol(
                icon: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.star_outline_rounded, size: 15, color: AppColors.gold),
                    Icon(Icons.star_outline_rounded, size: 15, color: AppColors.gold),
                    Icon(Icons.star_outline_rounded, size: 15, color: AppColors.gold),
                  ],
                ),
                title: '4.9 Rated',
                subtitle: 'by Our Guests',
                extra: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    5,
                    (_) => const Icon(
                      Icons.star_rounded,
                      size: 11,
                      color: AppColors.gold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCol({
    required Widget icon,
    required String title,
    required String subtitle,
    Widget? extra,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 24, child: Center(child: icon)),
          const SizedBox(height: 8),
          Text(
            title,
            style: AppText.body(
              13,
              color: AppColors.green,
              weight: FontWeight.w600,
              height: 1.2,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: AppText.body(10.5, color: AppColors.muted, height: 1.2),
            textAlign: TextAlign.center,
          ),
          if (extra != null) ...[
            const SizedBox(height: 4),
            extra,
          ],
        ],
      ),
    );
  }
}

class _PrimaryHeroButton extends StatefulWidget {
  const _PrimaryHeroButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_PrimaryHeroButton> createState() => _PrimaryHeroButtonState();
}

class _PrimaryHeroButtonState extends State<_PrimaryHeroButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.identity()
            ..translateByDouble(0.0, _hover ? -3.0 : 0.0, 0.0, 1.0),
          padding: const EdgeInsets.fromLTRB(24, 12, 13, 12),
          decoration: BoxDecoration(
            color: AppColors.green,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: _hover
                  ? AppColors.gold
                  : AppColors.gold.withValues(alpha: 0.42),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.green.withValues(alpha: _hover ? 0.30 : 0.16),
                blurRadius: _hover ? 24 : 14,
                offset: Offset(0, _hover ? 12 : 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: AppText.body(
                  13.5,
                  color: Colors.white,
                  weight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.65),
                  ),
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 13,
                  color: AppColors.goldLight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
