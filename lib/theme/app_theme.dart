import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppColors {
  static const green = Color(0xFF173D2B);
  static const greenDeep = Color(0xFF0E2F23);
  static const gold = Color(0xFFC29B47);
  static const goldDark = Color(0xFFA27C2F);
  static const goldLight = Color(0xFFE8C97A);

  /// Exact sampled background colors from Mockup 1 & Mockup 2
  static const headerBg = Color(0xFFFAF5EF);
  static const heroBg = Color(0xFFF7F1E5);
  static const cream = Color(0xFFFAF4EA);
  static const cardBg = Color(0xFFFCF9F2);

  static const ink = Color(0xFF1B241E);
  static const body = Color(0xFF566059);
  static const muted = Color(0xFF88918A);
  static const border = Color(0xFFE7DCCA);
  static const cardBorder = Color(0xFFEEE6D8);
}

abstract final class AppText {
  static TextStyle display(
    double size, {
    Color color = AppColors.green,
    FontWeight weight = FontWeight.w500,
    double height = 1.06,
  }) =>
      GoogleFonts.playfairDisplay(
        fontSize: size,
        height: height,
        fontWeight: weight,
        color: color,
      );

  static TextStyle displayItalic(
    double size, {
    Color color = AppColors.gold,
    FontWeight weight = FontWeight.w400,
    double height = 1.04,
  }) =>
      GoogleFonts.playfairDisplay(
        fontSize: size,
        height: height,
        fontWeight: weight,
        fontStyle: FontStyle.italic,
        color: color,
      );

  static TextStyle script(
    double size, {
    Color color = AppColors.green,
  }) =>
      GoogleFonts.greatVibes(
        fontSize: size,
        color: color,
        height: 1.0,
        fontWeight: FontWeight.w400,
      );

  static TextStyle body(
    double size, {
    Color color = AppColors.body,
    FontWeight weight = FontWeight.w400,
    double height = 1.5,
    double? letterSpacing,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        height: height,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
      );
}
