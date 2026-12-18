import 'package:flutter/material.dart';

/// Palet warna utama aplikasi Anthem.
/// Semua warna di widget WAJIB diambil dari sini atau dari [AppPalette].
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFF7B2FF7);
  static const Color secondary = Color(0xFFF107A3);
  static const Color accent = Color(0xFF00E5FF);

  // Status
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Netral
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Color(0x00000000);

  // Dark palette
  static const Color darkBackground = Color(0xFF0D0D12);
  static const Color darkSurface = Color(0xFF15151E);
  static const Color darkSurfaceAlt = Color(0xFF1E1E2A);
  static const Color darkBorder = Color(0xFF2A2A3A);
  static const Color darkTextPrimary = Color(0xFFF5F5FA);
  static const Color darkTextSecondary = Color(0xFFA1A1B5);
  static const Color darkTextMuted = Color(0xFF6B6B80);

  // Light palette
  static const Color lightBackground = Color(0xFFF6F5FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFEFEDF7);
  static const Color lightBorder = Color(0xFFE2E0EE);
  static const Color lightTextPrimary = Color(0xFF14141F);
  static const Color lightTextSecondary = Color(0xFF5B5B70);
  static const Color lightTextMuted = Color(0xFF9A9AAE);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [accent, primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient posterOverlay = LinearGradient(
    colors: [Color(0x00000000), Color(0x660D0D12), Color(0xF20D0D12)],
    stops: [0.3, 0.6, 1.0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFFD86F), Color(0xFFFC6262)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
