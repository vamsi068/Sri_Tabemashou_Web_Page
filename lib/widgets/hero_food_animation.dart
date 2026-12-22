import 'dart:async';
import 'package:flutter/material.dart';
import '../models/backend_models.dart';
import '../theme/app_theme.dart';
import 'hero_food_video_stub.dart'
    if (dart.library.js_interop) 'hero_food_video_web.dart';

/// Interactive Hero Drop-Build Food Video Stage powered 100% by Supabase
/// `hero_animations` records.
///
/// Plays each dish's drop-build video, holds briefly on the finished plate,
/// and automatically advances to the next dish in a continuous loop.
class HeroFoodAnimation extends StatefulWidget {
  const HeroFoodAnimation({
    super.key,
    required this.isCompact,
    required this.animations,
    required this.isLoading,
    this.autoAdvanceDelay = const Duration(milliseconds: 1800),
  });

  final bool isCompact;
  final List<HeroAnimationModel> animations;
  final bool isLoading;
  final Duration autoAdvanceDelay;

  @override
  State<HeroFoodAnimation> createState() => _HeroFoodAnimationState();
}

class _HeroFoodAnimationState extends State<HeroFoodAnimation> {
  int _activeIndex = 0;
  int _replayToken = 0;
  bool _copyShown = false;
  bool _isFinished = false;
  Timer? _autoAdvanceTimer;

  @override
  void dispose() {
    _autoAdvanceTimer?.cancel();
    super.dispose();
  }

  void _cancelAutoAdvance() {
    _autoAdvanceTimer?.cancel();
    _autoAdvanceTimer = null;
  }

  void _scheduleAutoAdvance() {
    _cancelAutoAdvance();
    if (!mounted || widget.animations.length <= 1) return;
    if (MediaQuery.disableAnimationsOf(context)) return;

    _autoAdvanceTimer = Timer(widget.autoAdvanceDelay, () {
      if (!mounted || widget.animations.length <= 1) return;
      _selectDish((_activeIndex + 1) % widget.animations.length);
    });
  }

  void _selectDish(int index) {
    _cancelAutoAdvance();
    if (index == _activeIndex) {
      _replay();
      return;
    }
    setState(() {
      _activeIndex = index;
      _copyShown = false;
      _isFinished = false;
    });
  }

  void _replay() {
    _cancelAutoAdvance();
    setState(() {
      _replayToken++;
      _copyShown = false;
      _isFinished = false;
    });
  }

  void _nextDish() {
    if (widget.animations.isEmpty) return;
    _selectDish((_activeIndex + 1) % widget.animations.length);
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final showCopy = reducedMotion || _copyShown;
    final hasData = widget.animations.isNotEmpty;
    final safeIndex = hasData ? _activeIndex.clamp(0, widget.animations.length - 1) : 0;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        widget.isCompact ? 0 : 12,
        widget.isCompact ? 4 : 16,
        widget.isCompact ? 0 : 36,
        widget.isCompact ? 8 : 20,
      ),
      child: AspectRatio(
        aspectRatio: widget.isCompact ? 1.15 : 1.32,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0C0B0B),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: AppColors.gold.withValues(alpha: 0.45),
              width: 1.3,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.greenDeep.withValues(alpha: 0.28),
                blurRadius: 48,
                offset: const Offset(0, 24),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(27),
            child: !hasData
                ? _buildEmptyOrLoadingState()
                : _buildActiveStage(
                    widget.animations[safeIndex],
                    safeIndex,
                    reducedMotion,
                    showCopy,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyOrLoadingState() {
    return Container(
      color: const Color(0xFF0C0B0B),
      padding: const EdgeInsets.all(28),
      alignment: Alignment.center,
      child: widget.isLoading
          ? const CircularProgressIndicator(color: AppColors.gold)
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.movie_filter_outlined, size: 36, color: AppColors.gold),
                const SizedBox(height: 12),
                Text(
                  'Hero Showcase Ready',
                  style: AppText.display(22, color: const Color(0xFFEFE3CF)),
                ),
                const SizedBox(height: 6),
                Text(
                  'Add rows to `hero_animations` in Supabase to play live drop-build food videos here.',
                  style: AppText.body(12.5, color: const Color(0xFF958A80)),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
    );
  }

  Widget _buildActiveStage(
    HeroAnimationModel dish,
    int safeIndex,
    bool reducedMotion,
    bool showCopy,
  ) {
    return Stack(
      fit: StackFit.expand,
      children: [
        PlatformDropBuildVideo(
          dish: dish,
          replayToken: _replayToken,
          reducedMotion: reducedMotion,
          onCopyReveal: () {
            if (mounted && !_copyShown) {
              setState(() => _copyShown = true);
            }
          },
          onBuildFinished: () {
            if (!mounted) return;
            if (!_isFinished) {
              setState(() => _isFinished = true);
            }
            _scheduleAutoAdvance();
          },
        ),
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.7, -0.7),
                radius: 1.1,
                colors: [
                  const Color(0xFF2E2C2B).withValues(alpha: 0.28),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xA60C0B0B),
                  Color(0x000C0B0B),
                  Color(0x000C0B0B),
                  Color(0xDE0C0B0B),
                ],
                stops: [0.0, 0.22, 0.58, 1.0],
              ),
            ),
          ),
        ),
        Positioned(
          left: 18,
          right: 18,
          top: 16,
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < widget.animations.length; i++) ...[
                        if (i > 0)
                          Container(
                            width: 1,
                            height: 14,
                            margin: const EdgeInsets.symmetric(horizontal: 12),
                            color: const Color(0x73EFE3CF),
                          ),
                        _buildDishTab(i, safeIndex, widget.animations[i].tabLabel),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Tooltip(
                message: 'Replay drop-build animation',
                child: InkWell(
                  onTap: _replay,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xAA0C0B0B),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: const Color(0x61EFE3CF)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _isFinished
                              ? Icons.replay_rounded
                              : Icons.local_fire_department_rounded,
                          size: 14,
                          color: AppColors.goldLight,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _isFinished ? 'Replay' : 'Building…',
                          style: AppText.body(
                            11,
                            color: const Color(0xFFEFE3CF),
                            weight: FontWeight.w500,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 22,
          right: 22,
          bottom: 18,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: AnimatedOpacity(
                  duration: Duration(milliseconds: reducedMotion ? 0 : 380),
                  curve: Curves.easeOut,
                  opacity: showCopy ? 1.0 : 0.0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'SIGNATURE DROP BUILD  •  0${safeIndex + 1} / 0${widget.animations.length}',
                        style: AppText.body(
                          10,
                          color: const Color(0xFFB9803A),
                          weight: FontWeight.w700,
                          letterSpacing: 2.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dish.title,
                        style: AppText.display(
                          widget.isCompact ? 24 : 30,
                          color: const Color(0xFFEFE3CF),
                          weight: FontWeight.w500,
                          height: 1.06,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dish.subtitle,
                        style: AppText.body(
                          12.5,
                          color: const Color(0xFF958A80),
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              if (widget.animations.length > 1)
                Tooltip(
                  message: 'Next dish animation',
                  child: InkWell(
                    onTap: _nextDish,
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.greenDeep.withValues(alpha: 0.85),
                        border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.75),
                        ),
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: AppColors.goldLight,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDishTab(int index, int safeIndex, String label) {
    final active = safeIndex == index;
    return InkWell(
      onTap: () => _selectDish(index),
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppText.body(
                11.5,
                color: active ? const Color(0xFFEFE3CF) : const Color(0xFF958A80),
                weight: FontWeight.w600,
                letterSpacing: 1.8,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 5),
            AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOutCubic,
              height: 2,
              width: active ? 44 : 0,
              color: const Color(0xFFB9803A),
            ),
          ],
        ),
      ),
    );
  }
}
