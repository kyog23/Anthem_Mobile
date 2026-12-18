import 'package:flutter/material.dart';

/// Spacing, radius, dan ukuran yang dipakai di seluruh aplikasi.
abstract final class AppSizes {
  // Spacing
  static const double s2 = 2;
  static const double s4 = 4;
  static const double s6 = 6;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;
  static const double s48 = 48;
  static const double s64 = 64;

  static const double pagePadding = 20;

  // Radius
  static const double r8 = 8;
  static const double r12 = 12;
  static const double r16 = 16;
  static const double r20 = 20;
  static const double r24 = 24;
  static const double r32 = 32;
  static const double rFull = 999;

  // Komponen
  static const double buttonHeight = 56;
  static const double inputHeight = 56;
  static const double bottomNavHeight = 72;
  static const double iconSm = 16;
  static const double iconMd = 22;
  static const double iconLg = 28;

  static const BorderRadius radius12 = BorderRadius.all(Radius.circular(r12));
  static const BorderRadius radius16 = BorderRadius.all(Radius.circular(r16));
  static const BorderRadius radius20 = BorderRadius.all(Radius.circular(r20));
  static const BorderRadius radius24 = BorderRadius.all(Radius.circular(r24));
  static const BorderRadius radiusFull = BorderRadius.all(Radius.circular(rFull));

  static const EdgeInsets pageInsets = EdgeInsets.symmetric(horizontal: pagePadding);

  // Durasi animasi
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 600);
}

/// Shortcut jarak vertikal / horizontal.
abstract final class Gap {
  static const SizedBox h4 = SizedBox(height: AppSizes.s4);
  static const SizedBox h8 = SizedBox(height: AppSizes.s8);
  static const SizedBox h12 = SizedBox(height: AppSizes.s12);
  static const SizedBox h16 = SizedBox(height: AppSizes.s16);
  static const SizedBox h20 = SizedBox(height: AppSizes.s20);
  static const SizedBox h24 = SizedBox(height: AppSizes.s24);
  static const SizedBox h32 = SizedBox(height: AppSizes.s32);
  static const SizedBox h40 = SizedBox(height: AppSizes.s40);

  static const SizedBox w4 = SizedBox(width: AppSizes.s4);
  static const SizedBox w8 = SizedBox(width: AppSizes.s8);
  static const SizedBox w12 = SizedBox(width: AppSizes.s12);
  static const SizedBox w16 = SizedBox(width: AppSizes.s16);
  static const SizedBox w20 = SizedBox(width: AppSizes.s20);
}
