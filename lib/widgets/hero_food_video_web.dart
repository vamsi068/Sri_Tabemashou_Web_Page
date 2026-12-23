import 'dart:async';
import 'dart:js_interop';
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;
import '../models/backend_models.dart';

/// Hardware-accelerated 3-layer HTML5 drop-build stage for Flutter Web
/// driven exclusively by trusted Supabase `hero_animations` records.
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
  bool _hasStartedPlaying = false;
  bool _revealed = false;
  bool _finished = false;
  int _generation = 0;

  @override
  void didUpdateWidget(covariant PlatformDropBuildVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dish.id != widget.dish.id ||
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

  void _finishToEndPlate(int gen) {
    if (!mounted || gen != _generation) return;
    _cancelTimers();
    _videoEl?.style.opacity = '1';
    _endImg?.style.opacity = '1';
    if (!_revealed) {
      _revealed = true;
      widget.onCopyReveal();
    }
    if (!_finished) {
      _finished = true;
      widget.onBuildFinished();
    }
  }

  void _loadAndPlayCurrentDish() {
    final video = _videoEl;
    final startImg = _startImg;
    final endImg = _endImg;
    if (video == null || startImg == null || endImg == null) return;

    _cancelTimers();
    final gen = ++_generation;
    _hasStartedPlaying = false;
    _revealed = false;
    _finished = false;

    final dish = widget.dish;
    if (dish.startStillUrl.isNotEmpty) {
      startImg.src = dish.startStillUrl;
      startImg.style.opacity = '1';
    } else {
      startImg.removeAttribute('src');
      startImg.style.opacity = '0';
    }
    startImg.style.objectPosition = dish.objectPosition;

    endImg.src = dish.endPlateUrl;
    endImg.alt = dish.endPlateAlt;
    endImg.style.objectPosition = dish.objectPosition;
    endImg.style.opacity = '0';

    video.style.objectPosition = dish.objectPosition;
    video.style.opacity = '0';

    if (widget.reducedMotion || dish.buildVideoUrl.isEmpty) {
      _finishToEndPlate(gen);
      return;
    }

    if (video.src != dish.buildVideoUrl) {
      video.src = dish.buildVideoUrl;
      video.load();
    }
    video.currentTime = 0;
    video.playbackRate = 1.0;

    _failsafeTimer = Timer(const Duration(seconds: 9), () {
      _finishToEndPlate(gen);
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

    try {
      final promise = video.play();
      promise.toDart.catchError((Object _) {
        _finishToEndPlate(gen);
        return null;
      });
    } catch (_) {
      _finishToEndPlate(gen);
    }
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
      ..preload = 'auto'
      ..crossOrigin = 'anonymous';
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

    video.onplaying = ((web.Event _) {
      if (!mounted) return;
      _hasStartedPlaying = true;
      video.style.opacity = '1';
    }).toJS;

    video.onended = ((web.Event _) {
      _finishToEndPlate(_generation);
    }).toJS;

    video.onerror = ((web.Event _) {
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
