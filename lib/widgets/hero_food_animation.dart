import 'dart:async';
import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import '../models/backend_models.dart';
import '../theme/app_theme.dart';
import 'hero_food_video_stub.dart'
    if (dart.library.js_interop) 'hero_food_video_web.dart';
import 'safe_media_image.dart';

/// Interactive Hero Drop-Build Food Stage powered 100% by Supabase
/// `hero_animations` records.
///
/// Plays each dish's drop-build video (or a cinematic animated plate reveal
/// when a dish only has a high-resolution plate image), holds briefly on the
/// finished plate, and automatically advances through every item in a continuous
/// loop while keeping the active tab scrolled into view.
class HeroFoodAnimation extends StatefulWidget {
  const HeroFoodAnimation({
    super.key,
    required this.isCompact,
    required this.animations,
    required this.isLoading,
    this.autoAdvanceDelay = const Duration(milliseconds: 1800),
    this.imageBuildDuration = const Duration(milliseconds: 2800),
  });

  final bool isCompact;
  final List<HeroAnimationModel> animations;
  final bool isLoading;
  final Duration autoAdvanceDelay;
  final Duration imageBuildDuration;

  @override
  State<HeroFoodAnimation> createState() => _HeroFoodAnimationState();
}

class _HeroFoodAnimationState extends State<HeroFoodAnimation> {
  final ScrollController _tabsScrollController = ScrollController();
  final List<GlobalKey> _tabKeys = <GlobalKey>[];

  int _activeIndex = 0;
  int _replayToken = 0;
  bool _copyShown = false;
  bool _isFinished = false;
  Timer? _autoAdvanceTimer;

  @override
  void initState() {
    super.initState();
    _syncTabKeys();
  }

  @override
  void didUpdateWidget(covariant HeroFoodAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animations.length != widget.animations.length) {
      _syncTabKeys();
      if (_activeIndex >= widget.animations.length) {
        _activeIndex = 0;
      }
    }
  }

  void _syncTabKeys() {
    while (_tabKeys.length < widget.animations.length) {
      _tabKeys.add(GlobalKey());
    }
    if (_tabKeys.length > widget.animations.length) {
      _tabKeys.removeRange(widget.animations.length, _tabKeys.length);
    }
  }

  @override
  void dispose() {
    _autoAdvanceTimer?.cancel();
    _tabsScrollController.dispose();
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

  void _scrollTabIntoView(int index) {
    if (!mounted || index < 0 || index >= _tabKeys.length) return;
    final ctx = _tabKeys[index].currentContext;
    if (ctx == null) return;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    Scrollable.ensureVisible(
      ctx,
      alignment: 0.5,
      duration: reducedMotion ? Duration.zero : const Duration(milliseconds: 420),
      curve: Curves.easeInOutCubic,
    );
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
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollTabIntoView(index));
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
        widget.isCompact ? 4 : 12,
        widget.isCompact ? 0 : 36,
        widget.isCompact ? 8 : 16,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: widget.isCompact ? 440 : 520,
        ),
        child: AspectRatio(
          aspectRatio: widget.isCompact ? 1.15 : 1.44,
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
                  'Add rows to `hero_animations` in Supabase to play live drop-build food showcases here.',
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
    final currentNum = (safeIndex + 1).toString().padLeft(2, '0');
    final totalNum = widget.animations.length.toString().padLeft(2, '0');
    final eyebrow = dish.sizeLabel.isNotEmpty
        ? 'SIGNATURE DROP BUILD  •  $currentNum / $totalNum  •  ${dish.sizeLabel.toUpperCase()}'
        : 'SIGNATURE DROP BUILD  •  $currentNum / $totalNum';

    return Stack(
      fit: StackFit.expand,
      children: [
        if (dish.hasVideo)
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
          )
        else
          _AnimatedDropBuildImage(
            dish: dish,
            replayToken: _replayToken,
            reducedMotion: reducedMotion,
            buildDuration: widget.imageBuildDuration,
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
                  Color(0xD90C0B0B),
                  Color(0x660C0B0B),
                  Color(0x000C0B0B),
                  Color(0x000C0B0B),
                  Color(0xEB0C0B0B),
                ],
                stops: [0.0, 0.14, 0.28, 0.56, 1.0],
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
                child: ShaderMask(
                  shaderCallback: (rect) => const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.transparent,
                      Colors.white,
                      Colors.white,
                      Colors.transparent,
                    ],
                    stops: [0.0, 0.04, 0.94, 1.0],
                  ).createShader(rect),
                  blendMode: BlendMode.dstIn,
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context).copyWith(
                      scrollbars: false,
                      dragDevices: const {
                        PointerDeviceKind.touch,
                        PointerDeviceKind.mouse,
                        PointerDeviceKind.trackpad,
                      },
                    ),
                    child: SingleChildScrollView(
                      controller: _tabsScrollController,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Row(
                        children: [
                          for (var i = 0; i < widget.animations.length; i++) ...[
                            if (i > 0)
                              Container(
                                width: 1,
                                height: 14,
                                margin: const EdgeInsets.symmetric(horizontal: 11),
                                color: const Color(0x73EFE3CF),
                              ),
                            _buildDishTab(i, safeIndex, widget.animations[i].tabLabel),
                          ],
                        ],
                      ),
                    ),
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
                        eyebrow,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          10,
                          color: const Color(0xFFB9803A),
                          weight: FontWeight.w700,
                          letterSpacing: 2.0,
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
                      if (dish.options.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: dish.options.take(3).map((opt) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0x9916120F),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppColors.gold.withValues(alpha: 0.42),
                                ),
                              ),
                              child: Text(
                                opt,
                                style: AppText.body(
                                  10.5,
                                  color: const Color(0xFFEFE3CF),
                                  weight: FontWeight.w500,
                                  height: 1.2,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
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
      key: index < _tabKeys.length ? _tabKeys[index] : null,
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

/// Cinematic drop-in + golden ember glow showcase used when a Supabase
/// `hero_animations` row provides a plate image without an `.mp4` drop-build video.
/// Matches the same reveal and finish lifecycle so continuous auto-advance works
/// seamlessly across all 10 dishes.
class _AnimatedDropBuildImage extends StatefulWidget {
  const _AnimatedDropBuildImage({
    required this.dish,
    required this.replayToken,
    required this.reducedMotion,
    required this.buildDuration,
    required this.onCopyReveal,
    required this.onBuildFinished,
  });

  final HeroAnimationModel dish;
  final int replayToken;
  final bool reducedMotion;
  final Duration buildDuration;
  final VoidCallback onCopyReveal;
  final VoidCallback onBuildFinished;

  @override
  State<_AnimatedDropBuildImage> createState() => _AnimatedDropBuildImageState();
}

class _AnimatedDropBuildImageState extends State<_AnimatedDropBuildImage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _revealed = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.buildDuration,
    )
      ..addListener(_handleTick)
      ..addStatusListener(_handleStatus);
    _startShowcase();
  }

  @override
  void didUpdateWidget(covariant _AnimatedDropBuildImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.buildDuration != widget.buildDuration) {
      _controller.duration = widget.buildDuration;
    }
    if (oldWidget.dish.id != widget.dish.id ||
        oldWidget.replayToken != widget.replayToken ||
        oldWidget.reducedMotion != widget.reducedMotion) {
      _startShowcase();
    }
  }

  void _startShowcase() {
    _revealed = false;
    _finished = false;
    if (widget.reducedMotion) {
      _controller.value = 1.0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (!_revealed) {
          _revealed = true;
          widget.onCopyReveal();
        }
        if (!_finished) {
          _finished = true;
          widget.onBuildFinished();
        }
      });
      return;
    }
    _controller.forward(from: 0.0);
  }

  void _handleTick() {
    if (!mounted) return;
    if (!_revealed && _controller.value >= 0.42) {
      _revealed = true;
      widget.onCopyReveal();
    }
  }

  void _handleStatus(AnimationStatus status) {
    if (!mounted) return;
    if (status == AnimationStatus.completed) {
      if (!_revealed) {
        _revealed = true;
        widget.onCopyReveal();
      }
      if (!_finished) {
        _finished = true;
        widget.onBuildFinished();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Alignment _parseAlignment(String objectPosition) {
    final parts = objectPosition.trim().split(RegExp(r'\s+'));
    double parseAxis(String raw, double fallback) {
      final clean = raw.replaceAll('%', '');
      final pct = double.tryParse(clean);
      if (pct == null) return fallback;
      return ((pct / 50.0) - 1.0).clamp(-1.0, 1.0);
    }

    final x = parts.isNotEmpty ? parseAxis(parts[0], 0.0) : 0.0;
    final y = parts.length > 1 ? parseAxis(parts[1], 0.0) : 0.0;
    return Alignment(x, y);
  }

  @override
  Widget build(BuildContext context) {
    final alignment = _parseAlignment(widget.dish.objectPosition);

    return ColoredBox(
      color: const Color(0xFF0C0B0B),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = Curves.easeOutCubic.transform(_controller.value);
          final dropT = Curves.easeOutQuart.transform(
            (_controller.value / 0.52).clamp(0.0, 1.0),
          );
          final opacity = (_controller.value / 0.30).clamp(0.0, 1.0);
          final translateY = -28.0 * (1.0 - dropT);
          final scale = 1.15 - (0.13 * t);

          // Warm ember/steam burst peaking mid-build (t ≈ 0.45) and fading softly
          final emberWave = _controller.value < 0.45
              ? (_controller.value / 0.45)
              : (1.0 - ((_controller.value - 0.45) / 0.55)).clamp(0.0, 1.0);

          return Stack(
            fit: StackFit.expand,
            children: [
              Opacity(
                opacity: widget.reducedMotion ? 1.0 : opacity,
                child: Transform.translate(
                  offset: Offset(0, widget.reducedMotion ? 0 : translateY),
                  child: Transform.scale(
                    scale: widget.reducedMotion ? 1.02 : scale,
                    child: child,
                  ),
                ),
              ),
              if (!widget.reducedMotion && emberWave > 0.01)
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(0.15, 0.25 - (0.35 * t)),
                        radius: 0.78,
                        colors: [
                          const Color(0xFFD99A46).withValues(alpha: 0.34 * emberWave),
                          const Color(0xFF8A4B1E).withValues(alpha: 0.16 * emberWave),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
        child: SafeMediaImage(
          url: widget.dish.endPlateUrl,
          fit: BoxFit.cover,
          alignment: alignment,
        ),
      ),
    );
  }
}
