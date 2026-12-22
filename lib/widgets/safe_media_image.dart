import 'package:flutter/material.dart';
import '../core/security_guard.dart';
import '../theme/app_theme.dart';

/// Renders a local asset or trusted HTTPS image URL validated through
/// [SecurityGuard.isTrustedMediaUrl], with an elegant branded placeholder
/// when a backend record has an empty or unavailable image URL.
class SafeMediaImage extends StatelessWidget {
  const SafeMediaImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.alignment = Alignment.center,
    this.fallbackIcon = Icons.restaurant_menu_rounded,
  });

  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final AlignmentGeometry alignment;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final trimmed = url.trim();
    if (!SecurityGuard.isTrustedMediaUrl(trimmed)) {
      return _placeholder();
    }

    if (trimmed.startsWith('assets/')) {
      return Image.asset(
        trimmed,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }

    return Image.network(
      trimmed,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      filterQuality: FilterQuality.high,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return _placeholder(loading: true);
      },
      errorBuilder: (_, _, _) => _placeholder(),
    );
  }

  Widget _placeholder({bool loading = false}) {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF3EBDD), Color(0xFFE7DBC6)],
        ),
      ),
      alignment: Alignment.center,
      child: loading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.gold,
              ),
            )
          : Icon(fallbackIcon, size: 34, color: AppColors.goldDark.withValues(alpha: 0.7)),
    );
  }
}
