import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/backend_models.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_ornaments.dart';
import '../widgets/safe_media_image.dart';

/// 100% Supabase-backed Gallery Page (reads live rows from `gallery_items`).
class GalleryPage extends StatefulWidget {
  const GalleryPage({
    super.key,
    required this.profile,
    required this.items,
    required this.isLoading,
    required this.onReserveTable,
    required this.onViewMenus,
  });

  final RestaurantProfile profile;
  final List<GalleryItemModel> items;
  final bool isLoading;
  final VoidCallback onReserveTable;
  final VoidCallback onViewMenus;

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  String _selectedFilter = 'All';

  List<String> get _filters {
    final cats = <String>{'All'};
    for (final item in widget.items) {
      if (item.category.isNotEmpty) cats.add(item.category);
    }
    return cats.toList();
  }

  List<GalleryItemModel> get _visibleItems => _selectedFilter == 'All'
      ? widget.items
      : widget.items.where((g) => g.category == _selectedFilter).toList();

  void _openLightbox(GalleryItemModel item) {
    final visible = _visibleItems;
    var currentIndex = visible.indexOf(item);
    if (currentIndex < 0) currentIndex = 0;

    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.84),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final current = visible[currentIndex];
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 500),
                          child: SafeMediaImage(
                            url: current.safeImageUrl,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          right: 12,
                          top: 12,
                          child: CircleAvatar(
                            backgroundColor: AppColors.greenDeep.withValues(alpha: 0.85),
                            child: IconButton(
                              onPressed: () => Navigator.of(ctx).pop(),
                              icon: const Icon(Icons.close_rounded, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  current.category.toUpperCase(),
                                  style: AppText.body(
                                    10.5,
                                    color: AppColors.goldDark,
                                    weight: FontWeight.w700,
                                    letterSpacing: 2.2,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(current.title, style: AppText.display(22, color: AppColors.green)),
                                const SizedBox(height: 4),
                                Text(current.caption, style: AppText.body(13, color: AppColors.body)),
                              ],
                            ),
                          ),
                          if (visible.length > 1) ...[
                            IconButton(
                              onPressed: () => setModalState(() {
                                currentIndex = (currentIndex - 1 + visible.length) % visible.length;
                              }),
                              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.green),
                            ),
                            IconButton(
                              onPressed: () => setModalState(() {
                                currentIndex = (currentIndex + 1) % visible.length;
                              }),
                              icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: AppColors.green),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 960;
    final padX = isCompact ? 18.0 : (width > 1360 ? 64.0 : 32.0);
    final items = _visibleItems;

    return Container(
      width: double.infinity,
      color: AppColors.heroBg,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(padX, 26, padX, 28),
            child: isCompact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLeftHeader(isCompact: true),
                      const SizedBox(height: 22),
                      _buildGridOrEmpty(items, isCompact: true),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 310, child: _buildLeftHeader(isCompact: false)),
                      const SizedBox(width: 24),
                      Expanded(child: _buildGridOrEmpty(items, isCompact: false)),
                    ],
                  ),
          ),
          _buildExperienceBanner(padX),
        ],
      ),
    );
  }

  Widget _buildGridOrEmpty(List<GalleryItemModel> items, {required bool isCompact}) {
    if (widget.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 80),
        child: Center(child: CircularProgressIndicator(color: AppColors.gold)),
      );
    }

    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(42),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        alignment: Alignment.center,
        child: Text(
          'No gallery photos found in Supabase `gallery_items` yet.\nRun supabase/security_firewall_and_schema.sql or add photos in Supabase.',
          style: AppText.body(14, color: AppColors.muted),
          textAlign: TextAlign.center,
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = isCompact ? (constraints.maxWidth > 540 ? 2 : 1) : 3;
        const spacing = 14.0;
        final tileW = (constraints.maxWidth - spacing * (cols - 1)) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in items)
              SizedBox(
                width: tileW,
                height: 230,
                child: _GalleryPhotoTile(
                  item: item,
                  onTap: () => _openLightbox(item),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildLeftHeader({required bool isCompact}) {
    final hSize = isCompact ? 38.0 : 52.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 22, height: 1.1, color: AppColors.gold),
            const SizedBox(width: 10),
            Text(
              'GALLERY',
              style: AppText.body(
                11.5,
                color: AppColors.goldDark,
                weight: FontWeight.w600,
                letterSpacing: 3.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Moments and',
          style: AppText.display(hSize, color: AppColors.green, height: 1.04),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Text(
              'Flavours',
              style: AppText.displayItalic(
                hSize + 4,
                color: AppColors.gold,
                height: 1.02,
              ),
            ),
            Positioned(
              left: 2,
              right: -18,
              bottom: -4,
              child: GoldBrushUnderline(width: isCompact ? 160 : 210),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'A glimpse into our craft, our space and the plates that bring three cuisines together — served live from Supabase.',
          style: AppText.body(13.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 20),

        Wrap(
          spacing: 6,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final f in _filters)
              InkWell(
                onTap: () => setState(() => _selectedFilter = f),
                borderRadius: BorderRadius.circular(999),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
                  decoration: BoxDecoration(
                    color: _selectedFilter == f ? AppColors.green : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    f,
                    style: AppText.body(
                      12.5,
                      color: _selectedFilter == f ? Colors.white : AppColors.body,
                      weight: _selectedFilter == f ? FontWeight.w600 : FontWeight.w500,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    ).animate().fadeIn(duration: 450.ms);
  }

  Widget _buildExperienceBanner(double padX) {
    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          children: [
            Text('Experience it ', style: AppText.displayItalic(30, color: AppColors.goldLight)),
            Text('for yourself.', style: AppText.display(30, color: Colors.white)),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Join us in ${widget.profile.city} — for lunch, dinner and private moments.',
          style: AppText.body(13, color: const Color(0xFFCBD5C0)),
        ),
      ],
    );

    final buttons = Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.gold,
            foregroundColor: AppColors.greenDeep,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          ),
          onPressed: widget.onReserveTable,
          child: const Text('Reserve a Table  →', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: BorderSide(color: AppColors.goldLight.withValues(alpha: 0.6)),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          ),
          onPressed: widget.onViewMenus,
          child: const Text('View Menus  →', style: TextStyle(fontWeight: FontWeight.w500)),
        ),
      ],
    );

    return Container(
      width: double.infinity,
      color: AppColors.greenDeep,
      padding: EdgeInsets.symmetric(horizontal: padX, vertical: 24),
      child: Wrap(
        spacing: 24,
        runSpacing: 16,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [left, buttons],
      ),
    );
  }
}

class _GalleryPhotoTile extends StatefulWidget {
  const _GalleryPhotoTile({required this.item, required this.onTap});

  final GalleryItemModel item;
  final VoidCallback onTap;

  @override
  State<_GalleryPhotoTile> createState() => _GalleryPhotoTileState();
}

class _GalleryPhotoTileState extends State<_GalleryPhotoTile> {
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
          duration: const Duration(milliseconds: 220),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _hover ? AppColors.gold : Colors.transparent,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _hover ? 0.18 : 0.08),
                blurRadius: _hover ? 24 : 10,
                offset: Offset(0, _hover ? 10 : 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: AnimatedScale(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              scale: _hover ? 1.05 : 1.0,
              child: SafeMediaImage(
                url: widget.item.safeImageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
