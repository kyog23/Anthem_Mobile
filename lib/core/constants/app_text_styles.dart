import 'package:flutter/material.dart';

/// Text style terpusat. Warna tidak di-set di sini agar mengikuti tema
/// (gunakan `.copyWith(color: ...)` bila butuh warna khusus).
abstract final class AppTextStyles {
  static const String _headingFamily = 'Plus Jakarta Sans';
  static const String _bodyFamily = 'Inter';

  static TextStyle _heading(double size, FontWeight weight, {double? height}) =>
      TextStyle(
        fontFamily: _headingFamily,
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: -0.3,
      );

  static TextStyle _body(double size, FontWeight weight, {double? height}) =>
      TextStyle(
        fontFamily: _bodyFamily,
        fontSize: size,
        fontWeight: weight,
        height: height,
      );

  // Display
  static TextStyle get displayLarge => _heading(36, FontWeight.w800, height: 1.1);
  static TextStyle get displayMedium => _heading(30, FontWeight.w800, height: 1.15);

  // Headline
  static TextStyle get headlineLarge => _heading(26, FontWeight.w700, height: 1.2);
  static TextStyle get headlineMedium => _heading(22, FontWeight.w700, height: 1.25);
  static TextStyle get headlineSmall => _heading(20, FontWeight.w700, height: 1.3);

  // Title
  static TextStyle get titleLarge => _heading(18, FontWeight.w700, height: 1.3);
  static TextStyle get titleMedium => _heading(16, FontWeight.w600, height: 1.35);
  static TextStyle get titleSmall => _heading(14, FontWeight.w600, height: 1.4);

  // Body
  static TextStyle get bodyLarge => _body(16, FontWeight.w400, height: 1.5);
  static TextStyle get bodyMedium => _body(14, FontWeight.w400, height: 1.5);
  static TextStyle get bodySmall => _body(12, FontWeight.w400, height: 1.45);

  // Label
  static TextStyle get labelLarge => _body(15, FontWeight.w600, height: 1.3);
  static TextStyle get labelMedium => _body(13, FontWeight.w600, height: 1.3);
  static TextStyle get labelSmall => _body(11, FontWeight.w600, height: 1.3);

  static TextTheme textTheme(Color primary, Color secondary) => TextTheme(
        displayLarge: displayLarge.copyWith(color: primary),
        displayMedium: displayMedium.copyWith(color: primary),
        headlineLarge: headlineLarge.copyWith(color: primary),
        headlineMedium: headlineMedium.copyWith(color: primary),
        headlineSmall: headlineSmall.copyWith(color: primary),
        titleLarge: titleLarge.copyWith(color: primary),
        titleMedium: titleMedium.copyWith(color: primary),
        titleSmall: titleSmall.copyWith(color: primary),
        bodyLarge: bodyLarge.copyWith(color: primary),
        bodyMedium: bodyMedium.copyWith(color: secondary),
        bodySmall: bodySmall.copyWith(color: secondary),
        labelLarge: labelLarge.copyWith(color: primary),
        labelMedium: labelMedium.copyWith(color: primary),
        labelSmall: labelSmall.copyWith(color: secondary),
      );
}
