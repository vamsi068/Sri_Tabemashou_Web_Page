import 'package:flutter/material.dart';
import 'hero_food_video_data.dart';

/// Fallback 3-layer food stage for non-web platforms and VM widget tests.
class PlatformDropBuildVideo extends StatefulWidget {
  const PlatformDropBuildVideo({
    super.key,
    required this.dish,
    required this.replayToken,
    required this.reducedMotion,
    required this.onCopyReveal,
    required this.onBuildFinished,
  });

  final DropBuildDish dish;
  final int replayToken;
  final bool reducedMotion;
  final VoidCallback onCopyReveal;
  final VoidCallback onBuildFinished;

  @override
  State<PlatformDropBuildVideo> createState() => _PlatformDropBuildVideoState();
}

class _PlatformDropBuildVideoState extends State<PlatformDropBuildVideo> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onCopyReveal();
      widget.onBuildFinished();
    });
  }

  @override
  void didUpdateWidget(covariant PlatformDropBuildVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dish.id != widget.dish.id ||
        oldWidget.replayToken != widget.replayToken) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.onCopyReveal();
        widget.onBuildFinished();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0C0B0B),
      child: Image.network(
        widget.dish.endPlateUrl,
        fit: BoxFit.cover,
        alignment: const Alignment(0.24, 0.0),
        errorBuilder: (_, _, _) => Image.asset(
          'assets/hero/hero_stage.png',
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
