import 'package:flutter/material.dart';

/// Scroll-triggered 3D perspective reveal matching the HTML `.reveal` class
/// (`translateY(50px) rotateX(12deg)` fading cleanly into place).
class ScrollReveal extends StatefulWidget {
  const ScrollReveal({
    super.key,
    required this.scrollController,
    required this.child,
    this.duration = const Duration(milliseconds: 750),
  });

  final ScrollController scrollController;
  final Widget child;
  final Duration duration;

  @override
  State<ScrollReveal> createState() => _ScrollRevealState();
}

class _ScrollRevealState extends State<ScrollReveal> {
  final _key = GlobalKey();
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_checkVisibility);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisibility());
  }

  @override
  void didUpdateWidget(covariant ScrollReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController.removeListener(_checkVisibility);
      widget.scrollController.addListener(_checkVisibility);
    }
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_checkVisibility);
    super.dispose();
  }

  void _checkVisibility() {
    if (_visible || !mounted) return;
    final box = _key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final vh = MediaQuery.sizeOf(context).height;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top < vh * 0.92) {
      setState(() => _visible = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final show = disableAnim || _visible;

    return KeyedSubtree(
      key: _key,
      child: AnimatedOpacity(
        duration: widget.duration,
        curve: Curves.easeOutCubic,
        opacity: show ? 1.0 : 0.0,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: show ? 0.0 : 1.0, end: show ? 0.0 : 1.0),
          duration: widget.duration,
          curve: Curves.easeOutCubic,
          builder: (context, t, child) => Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..translateByDouble(0.0, 44.0 * t, 0.0, 1.0)
              ..rotateX(0.18 * t),
            child: child,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
