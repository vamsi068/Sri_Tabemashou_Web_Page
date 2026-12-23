import 'dart:async';
import 'dart:js_interop';
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;
import '../models/backend_models.dart';

/// Hardware-accelerated 3-layer HTML5 drop-build stage for Flutter Web
/// driven exclusively by trusted Supabase `hero_animations` records.
///
/// Supports both remote HTTPS drop-build clips (3-layer start still + MP4 +
/// end plate) and bundled Flutter Web `assets/...` MP4 clips (freezing cleanly
/// on the video's own final frame when no matching start still is provided).
class PlatformDropBuildVideo extends StatefulWidget {
  const PlatformDropBuildVideo({
    super.key,
    required this.dish,
    required this.replayToken,
    required this.reducedMotion,
    required this.onCopyReveal,
    required this.onBuildFinished,
  });

  final HeroAnimationModel dish;
  final int replayToken;
  final bool reducedMotion;
  final VoidCallback onCopyReveal;
  final VoidCallback onBuildFinished;

  @override
  State<PlatformDropBuildVideo> createState() => _PlatformDropBuildVideoState();
}

class _PlatformDropBuildVideoState extends State<PlatformDropBuildVideo> {
  web.HTMLVideoElement? _videoEl;
  web.HTMLImageElement? _startImg;
  web.HTMLImageElement? _endImg;

  Timer? _failsafeTimer;
  Timer? _pollTimer;
  String _loadedVideoSrc = '';
  bool _retriedAlternateAssetPath = false;
  bool _hasStartedPlaying = false;
  bool _revealed = false;
  bool _finished = false;
  int _generation = 0;

  String _resolveWebMediaSrc(String url) {
    final trimmed = url.trim();
    if (trimmed.startsWith('assets/')) {
      return 'assets/$trimmed';
    }
    return trimmed;
  }

  @override
  void didUpdateWidget(covariant PlatformDropBuildVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dish.id != widget.dish.id ||
        oldWidget.dish.buildVideoUrl != widget.dish.buildVideoUrl ||
        oldWidget.replayToken != widget.replayToken ||
        oldWidget.reducedMotion != widget.reducedMotion) {
      _loadAndPlayCurrentDish();
    }
  }

  @override
  void dispose() {
    _cancelTimers();
    _videoEl?.pause();
    super.dispose();
  }

  void _cancelTimers() {
    _failsafeTimer?.cancel();
    _failsafeTimer = null;
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  void _finishToEndPlate(int gen, {bool showEndStill = true}) {
    if (!mounted || gen != _generation) return;
    _cancelTimers();
    _videoEl?.style.opacity = '1';

    // When a standalone MP4 played cleanly without a separate start still,
    // freeze on the video's exact final frame instead of snapping to a
    // different stock photo. Otherwise fade in the matching end plate.
    final shouldShowEndImage =
        showEndStill &&
        widget.dish.endPlateUrl.isNotEmpty &&
        (!_hasStartedPlaying || widget.dish.startStillUrl.isNotEmpty || widget.reducedMotion);
    _endImg?.style.opacity = shouldShowEndImage ? '1' : '0';

    if (!_revealed) {
      _revealed = true;
      widget.onCopyReveal();
    }
    if (!_finished) {
      _finished = true;
      widget.onBuildFinished();
    }
  }

  void _playSource(web.HTMLVideoElement video, String src, int gen) {
    if (src.startsWith('https://')) {
      video.crossOrigin = 'anonymous';
    } else {
      video.removeAttribute('crossorigin');
    }

    video
      ..muted = true
      ..defaultMuted = true
      ..playsInline = true
      ..playbackRate = 1.0;

    if (_loadedVideoSrc != src) {
      _loadedVideoSrc = src;
      video.src = src;
      video.load();
    } else {
      try {
        video.currentTime = 0;
      } catch (_) {}
    }

    try {
      final promise = video.play();
      promise.toDart.catchError((Object _) {
        if (mounted && gen == _generation) {
          _finishToEndPlate(gen);
        }
        return null;
      });
    } catch (_) {
      _finishToEndPlate(gen);
    }
  }

  void _loadAndPlayCurrentDish() {
    final video = _videoEl;
    final startImg = _startImg;
    final endImg = _endImg;
    if (video == null || startImg == null || endImg == null) return;

    _cancelTimers();
    final gen = ++_generation;
    _retriedAlternateAssetPath = false;
    _hasStartedPlaying = false;
    _revealed = false;
    _finished = false;

    final dish = widget.dish;
    if (dish.startStillUrl.isNotEmpty) {
      startImg.src = _resolveWebMediaSrc(dish.startStillUrl);
      startImg.style.opacity = '1';
    } else {
      startImg.removeAttribute('src');
      startImg.style.opacity = '0';
    }
    startImg.style.objectPosition = dish.objectPosition;

    if (dish.endPlateUrl.isNotEmpty) {
      endImg.src = _resolveWebMediaSrc(dish.endPlateUrl);
      endImg.alt = dish.endPlateAlt;
    } else {
      endImg.removeAttribute('src');
    }
    endImg.style.objectPosition = dish.objectPosition;
    endImg.style.opacity = '0';

    video.style.objectPosition = dish.objectPosition;
    video.style.opacity = '0';

    if (widget.reducedMotion || dish.buildVideoUrl.isEmpty) {
      _finishToEndPlate(gen);
      return;
    }

    // Failsafe if video never begins playing (network block / autoplay denied)
    _failsafeTimer = Timer(const Duration(seconds: 9), () {
      if (!_hasStartedPlaying) {
        _finishToEndPlate(gen);
      }
    });

    _pollTimer = Timer.periodic(const Duration(milliseconds: 33), (_) {
      if (!mounted || gen != _generation) {
        _cancelTimers();
        return;
      }
      if (!_revealed && _hasStartedPlaying && video.currentTime >= dish.revealSeconds) {
        _revealed = true;
        widget.onCopyReveal();
      }
      if (_hasStartedPlaying && video.ended) {
        _finishToEndPlate(gen);
      }
    });

    final resolvedVideoSrc = _resolveWebMediaSrc(dish.buildVideoUrl);
    _playSource(video, resolvedVideoSrc, gen);
  }

  void _onElementCreated(Object element) {
    final container = element as web.HTMLDivElement;
    container.style
      ..position = 'relative'
      ..width = '100%'
      ..height = '100%'
      ..overflow = 'hidden'
      ..backgroundColor = '#0c0b0b'
      ..pointerEvents = 'none';

    void styleLayer(web.HTMLElement el, int zIndex) {
      el.style
        ..position = 'absolute'
        ..inset = '0'
        ..width = '100%'
        ..height = '100%'
        ..objectFit = 'cover'
        ..objectPosition = widget.dish.objectPosition
        ..zIndex = '$zIndex'
        ..pointerEvents = 'none';
    }

    final startImg = web.HTMLImageElement()..alt = '';
    styleLayer(startImg, 1);

    final video = web.HTMLVideoElement()
      ..muted = true
      ..defaultMuted = true
      ..playsInline = true
      ..preload = 'auto';
    video.setAttribute('muted', '');
    video.setAttribute('playsinline', '');
    styleLayer(video, 2);
    video.style
      ..opacity = '0'
      ..transition = 'opacity 140ms ease-out';

    final endImg = web.HTMLImageElement()..alt = widget.dish.endPlateAlt;
    styleLayer(endImg, 3);
    endImg.style
      ..opacity = '0'
      ..transition = 'opacity 180ms ease-out';

    video.onloadeddata = ((web.Event _) {
      if (!mounted) return;
      // Show the first video frame right away for standalone MP4s (no start still)
      if (widget.dish.startStillUrl.isEmpty) {
        video.style.opacity = '1';
      }
    }).toJS;

    video.onplaying = ((web.Event _) {
      if (!mounted) return;
      _hasStartedPlaying = true;
      video.style.opacity = '1';
      // Once playback starts, replace the 9s startup failsafe with a generous
      // 30s playback guard so longer clips (10s+) never get cut off early.
      final activeGen = _generation;
      _failsafeTimer?.cancel();
      _failsafeTimer = Timer(const Duration(seconds: 30), () {
        _finishToEndPlate(activeGen);
      });
    }).toJS;

    video.onended = ((web.Event _) {
      _finishToEndPlate(_generation);
    }).toJS;

    video.onerror = ((web.Event _) {
      final rawUrl = widget.dish.buildVideoUrl.trim();
      if (!_retriedAlternateAssetPath && rawUrl.startsWith('assets/')) {
        _retriedAlternateAssetPath = true;
        _loadedVideoSrc = '';
        _playSource(video, rawUrl, _generation);
        return;
      }
      _finishToEndPlate(_generation);
    }).toJS;

    container
      ..append(startImg)
      ..append(video)
      ..append(endImg);

    _startImg = startImg;
    _videoEl = video;
    _endImg = endImg;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadAndPlayCurrentDish();
    });
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView.fromTagName(
      tagName: 'div',
      onElementCreated: _onElementCreated,
    );
  }
}
