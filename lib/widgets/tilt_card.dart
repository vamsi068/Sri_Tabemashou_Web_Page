import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

typedef TiltCardBuilder = Widget Function(
  BuildContext context,
  bool isHovering,
  double tiltX,
  double tiltY,
);

/// Interactive 3D perspective tilt card with gold hover halo.
///
/// Supports either a plain [child] or a [builder] that receives live hover state
/// and normalized tilt coordinates so inner elements (like dish imagery) can lift
/// forward in 3D Z-space independently.
class TiltCard extends StatefulWidget {
  const TiltCard({
    super.key,
    this.child,
    this.builder,
    this.radius = 24,
  }) : assert(child != null || builder != null);

  final Widget? child;
  final TiltCardBuilder? builder;
  final double radius;

  @override
  State<TiltCard> createState() => _TiltCardState();
}

class _TiltCardState extends State<TiltCard> {
  double _nx = 0;
  double _ny = 0;
  bool _hover = false;

  void _update(Offset local) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final size = box.size;
    if (size.width <= 0 || size.height <= 0) return;
    setState(() {
      _hover = true;
      _nx = ((local.dx / size.width) - 0.5).clamp(-0.5, 0.5);
      _ny = ((local.dy / size.height) - 0.5).clamp(-0.5, 0.5);
    });
  }

  void _reset() {
    if (!_hover && _nx == 0 && _ny == 0) return;
    setState(() {
      _hover = false;
      _nx = 0;
      _ny = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final content = widget.builder != null
        ? widget.builder!(context, _hover, _nx, _ny)
        : widget.child!;

    if (MediaQuery.disableAnimationsOf(context)) return content;

    final rotY = _nx * 0.24;
    final rotX = -_ny * 0.24;

    final Matrix4 transform = _hover
        ? (Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateX(rotX)
          ..rotateY(rotY)
          ..translateByDouble(0.0, -8.0, 0.0, 1.0)
          ..scaleByDouble(1.02, 1.02, 1.0, 1.0))
        : Matrix4.identity();

    return MouseRegion(
      onHover: (e) => _update(e.localPosition),
      onExit: (_) => _reset(),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onPanUpdate: (d) => _update(d.localPosition),
        onPanEnd: (_) => _reset(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          transformAlignment: Alignment.center,
          transform: transform,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            boxShadow: [
              BoxShadow(
                color: _hover
                    ? AppColors.green.withValues(alpha: 0.18)
                    : Colors.black.withValues(alpha: 0.06),
                blurRadius: _hover ? 44 : 20,
                offset: Offset(0, _hover ? 26 : 12),
              ),
              if (_hover)
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: 0.28),
                  blurRadius: 18,
                  spreadRadius: 0.5,
                ),
            ],
          ),
          child: RepaintBoundary(child: content),
        ),
      ),
    );
  }
}
