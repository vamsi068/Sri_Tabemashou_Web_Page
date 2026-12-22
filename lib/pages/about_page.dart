import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/backend_models.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_ornaments.dart';
import '../widgets/parallax_layer.dart';

/// Backend-driven About / Our Story page powered by Supabase `site_settings`
/// and `public_restaurant_profile`.
class AboutPage extends StatefulWidget {
  const AboutPage({
    super.key,
    required this.profile,
    required this.dishCount,
    required this.onExploreMenus,
    required this.onGoToGallery,
  });

  final RestaurantProfile profile;
  final int dishCount;
  final VoidCallback onExploreMenus;
  final VoidCallback onGoToGallery;

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  final _offset = ValueNotifier<Offset>(Offset.zero);

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 960;
    final leftPad = isCompact ? 20.0 : (width > 1360 ? 78.0 : 44.0);

    return Container(
      width: double.infinity,
      color: AppColors.heroBg,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned(
            left: -14,
            top: 8,
            child: BotanicalCornerAccent(size: 165, opacity: 0.24),
          ),
          if (!isCompact)
            Positioned(
              left: -18,
              top: 200,
              child: IgnorePointer(
                child: Text(
                  '&',
                  style: AppText.displayItalic(
                    210,
                    color: AppColors.gold.withValues(alpha: 0.08),
                  ),
                ),
              ),
            ),

          if (isCompact)
            Padding(
              padding: EdgeInsets.fromLTRB(leftPad, 28, leftPad, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLeftStory(isCompact: true),
                  const SizedBox(height: 28),
                  _buildRightChefStage(),
                ],
              ),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 10,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(leftPad, 30, 14, 30),
                    child: _buildLeftStory(isCompact: false),
                  ),
                ),
                Expanded(
                  flex: 11,
                  child: _buildRightChefStage(),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildLeftStory({required bool isCompact}) {
    final hSize = isCompact ? 40.0 : 60.0;
    final p = widget.profile;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(width: 28, height: 1.2, color: AppColors.gold),
        const SizedBox(height: 12),
        Text(
          'ABOUT US  •  OUR STORY',
          style: AppText.body(
            11.5,
            color: AppColors.goldDark,
            weight: FontWeight.w600,
            letterSpacing: 3.2,
          ),
        ),
        const SizedBox(height: 14),

        Text(
          'Our Story',
          style: AppText.display(hSize, color: AppColors.green, height: 1.02),
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Three ',
              style: AppText.display(hSize, color: AppColors.green, height: 1.02),
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Text(
                  'Kitchens',
                  style: AppText.displayItalic(
                    hSize + 2,
                    color: AppColors.gold,
                    height: 1.0,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: -20,
                  bottom: -6,
                  child: GoldBrushUnderline(width: isCompact ? 180 : 250),
                ),
              ],
            ),
          ],
        ),
        Text(
          'One Table',
          style: AppText.display(hSize, color: AppColors.green, height: 1.04),
        ),
        const SizedBox(height: 18),

        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Text(
            p.aboutStory.isNotEmpty
                ? p.aboutStory
                : 'Crafted fresh in ${p.city} — update your brand story in Supabase `site_settings`.',
            style: AppText.body(14, color: AppColors.body, height: 1.65),
          ),
        ),
        const SizedBox(height: 22),

        Container(
          constraints: const BoxConstraints(maxWidth: 520),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.border),
              bottom: BorderSide(color: AppColors.border),
            ),
          ),
          child: isCompact
              ? Column(
                  children: [
                    _pillar(Icons.spa_outlined, 'Japanese Precision', 'Discipline in every cut, broth and detail.'),
                    const SizedBox(height: 10),
                    _pillar(Icons.eco_outlined, 'Thai Soul', 'Warmth, balance and vibrant local flavour.'),
                    const SizedBox(height: 10),
                    _pillar(Icons.local_fire_department_outlined, 'Indo-Chinese Fire', 'Bold woks, spices and soulful heat.'),
                  ],
                )
              : IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: _pillar(Icons.spa_outlined, 'Japanese Precision', 'Discipline in every cut, broth and detail.'),
                      ),
                      Container(width: 1, margin: const EdgeInsets.symmetric(horizontal: 10), color: AppColors.border),
                      Expanded(
                        child: _pillar(Icons.eco_outlined, 'Thai Soul', 'Warmth, balance and vibrant local flavour.'),
                      ),
                      Container(width: 1, margin: const EdgeInsets.symmetric(horizontal: 10), color: AppColors.border),
                      Expanded(
                        child: _pillar(Icons.local_fire_department_outlined, 'Indo-Chinese Fire', 'Bold woks, spices and soulful heat.'),
                      ),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 20),

        Wrap(
          spacing: 22,
          runSpacing: 14,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.chefName.isNotEmpty ? p.chefName : 'Chef Sri',
                  style: AppText.script(36, color: AppColors.goldDark),
                ),
                Text(
                  p.chefTitle.isNotEmpty ? p.chefTitle : 'EXECUTIVE CHEF & FOUNDER',
                  style: AppText.body(
                    9.5,
                    color: AppColors.body,
                    weight: FontWeight.w600,
                    letterSpacing: 1.5,
                    height: 1.25,
                  ),
                ),
              ],
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.fromLTRB(22, 13, 14, 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                  side: BorderSide(color: AppColors.gold.withValues(alpha: 0.45)),
                ),
              ),
              onPressed: widget.onExploreMenus,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Discover Our Philosophy', style: TextStyle(fontSize: 13)),
                  const SizedBox(width: 10),
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.goldLight.withValues(alpha: 0.7)),
                    ),
                    child: const Icon(Icons.arrow_forward_rounded, size: 12, color: AppColors.goldLight),
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: widget.onGoToGallery,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.only(bottom: 3),
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: AppColors.gold)),
                    ),
                    child: Text(
                      'Meet Our Team',
                      style: AppText.body(13.5, color: AppColors.green, weight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.arrow_forward_rounded, size: 15, color: AppColors.goldDark),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),

        Container(
          constraints: const BoxConstraints(maxWidth: 520),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.border),
              bottom: BorderSide(color: AppColors.border),
            ),
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Expanded(child: _metric(p.establishedYear, 'Established in\n${p.city}')),
                Container(width: 1, color: AppColors.border),
                Expanded(
                  child: _metric(
                    '${p.cuisines.isNotEmpty ? p.cuisines.length : 3}',
                    'Cuisines,\nOne Kitchen',
                  ),
                ),
                Container(width: 1, color: AppColors.border),
                Expanded(
                  child: _metric(
                    widget.dishCount > 0 ? '${widget.dishCount}+' : 'Live',
                    'Signature Dishes',
                  ),
                ),
                Container(width: 1, color: AppColors.border),
                Expanded(
                  child: _metric(
                    p.guestRating.toStringAsFixed(1),
                    'Rated by Our Guests',
                    stars: true,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        Wrap(
          spacing: 16,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (p.address.isNotEmpty)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.location_on_outlined, size: 15, color: AppColors.goldDark),
                  const SizedBox(width: 5),
                  Text(p.address, style: AppText.body(12.5, color: AppColors.green, weight: FontWeight.w500)),
                ],
              ),
            if (!isCompact && p.address.isNotEmpty && p.openHours.isNotEmpty)
              Container(width: 1, height: 13, color: AppColors.border),
            if (p.openHours.isNotEmpty)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.access_time_rounded, size: 15, color: AppColors.goldDark),
                  const SizedBox(width: 6),
                  Text(p.openHours, style: AppText.body(12.5, color: AppColors.green, weight: FontWeight.w500)),
                ],
              ),
          ],
        ),
      ],
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.05, end: 0);
  }

  Widget _pillar(IconData icon, String title, String sub) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.gold),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.body(11.5, color: AppColors.green, weight: FontWeight.w600, height: 1.2)),
              const SizedBox(height: 3),
              Text(sub, style: AppText.body(10.5, color: AppColors.muted, height: 1.3)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _metric(String value, String label, {bool stars = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: AppText.display(26, color: AppColors.green, weight: FontWeight.w500)),
          if (stars) ...[
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (_) => const Icon(Icons.star_rounded, size: 11, color: AppColors.gold),
              ),
            ),
          ],
          const SizedBox(height: 3),
          Text(
            label,
            style: AppText.body(10.5, color: AppColors.body, height: 1.25),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRightChefStage() {
    return ParallaxArea(
      offset: _offset,
      child: AspectRatio(
        aspectRatio: 1040 / 993,
        child: ParallaxLayer(
          offset: _offset,
          depth: 10,
          child: Image.asset(
            'assets/pages/about_chef_stage.png',
            fit: BoxFit.contain,
            alignment: Alignment.centerRight,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }
}
