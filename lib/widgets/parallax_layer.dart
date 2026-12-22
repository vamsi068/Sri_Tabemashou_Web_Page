import 'package:flutter/material.dart';

class ParallaxLayer extends StatelessWidget {
  const ParallaxLayer({
    super.key,
    required this.offset,
    required this.depth,
    required this.child,
  });

  final ValueNotifier<Offset> offset;
  final double depth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return ValueListenableBuilder<Offset>(
      valueListenable: offset,
      builder: (context, v, child) => Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..translateByDouble(v.dx * depth, v.dy * depth, 0.0, 1.0)
          ..rotateY(v.dx * depth * 0.0014)
          ..rotateX(-v.dy * depth * 0.0014),
        child: child,
      ),
      child: RepaintBoundary(child: child),
    );
  }
}

class ParallaxArea extends StatelessWidget {
  const ParallaxArea({
    super.key,
    required this.offset,
    required this.child,
  });

  final ValueNotifier<Offset> offset;
  final Widget child;

  void _update(Offset local, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    offset.value = Offset(
      ((local.dx / size.width) - 0.5) * 2,
      ((local.dy / size.height) - 0.5) * 2,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return LayoutBuilder(
      builder: (context, c) {
        final size = Size(c.maxWidth, c.maxHeight);
        return MouseRegion(
          onHover: (e) => _update(e.localPosition, size),
          onExit: (_) => offset.value = Offset.zero,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onPanUpdate: (d) => _update(d.localPosition, size),
            onPanEnd: (_) => offset.value = Offset.zero,
            child: child,
          ),
        );
      },
    );
  }
}
