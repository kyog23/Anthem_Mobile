import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../constants/app_text_styles.dart';
import '../theme/app_palette.dart';
import 'section_header.dart';

/// Logo Aftertix: ikon tiket konser berlapis dalam badge gradient + wordmark dual-tone.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 56,
    this.showText = true,
    this.showIcon = true,
    this.textSize = 22,
    this.subtitle,
  });

  final double size;
  final bool showText;
  final bool showIcon;
  final double textSize;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final wordmarkStyle = AppTextStyles.headlineMedium.copyWith(
      fontSize: textSize,
      letterSpacing: -0.6,
      fontWeight: FontWeight.w800,
      height: 1.05,
    );

    final wordmark = Semantics(
      label: 'Aftertix',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            'After',
            style: wordmarkStyle.copyWith(color: p.textPrimary),
          ),
          GradientText(
            'tix',
            style: wordmarkStyle,
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.secondary, AppColors.accent],
              stops: [0.0, 0.62, 1.0],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ],
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showIcon)
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF8B3DFF), Color(0xFF7B2FF7), Color(0xFFF107A3)],
                stops: [0.0, 0.45, 1.0],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(size * 0.28),
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.26),
                width: math.max(1.0, size * 0.022),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.42),
                  blurRadius: size * 0.42,
                  offset: Offset(0, size * 0.14),
                ),
                BoxShadow(
                  color: AppColors.secondary.withValues(alpha: 0.28),
                  blurRadius: size * 0.65,
                  offset: Offset(size * 0.06, size * 0.22),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Kilau halus di sudut atas badge (efek kaca).
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: size * 0.48,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(size * 0.26),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.white.withValues(alpha: 0.22),
                          AppColors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                // Tiket belakang (efek tumpukan 2 tiket konser).
                Transform.translate(
                  offset: Offset(size * 0.03, -size * 0.04),
                  child: Transform.rotate(
                    angle: 0.16,
                    child: CustomPaint(
                      size: Size(size * 0.60, size * 0.39),
                      painter: const _TicketMarkPainter(isBackStub: true),
                    ),
                  ),
                ),
                // Tiket utama di depan.
                Transform.translate(
                  offset: Offset(-size * 0.015, size * 0.02),
                  child: Transform.rotate(
                    angle: -0.20,
                    child: CustomPaint(
                      size: Size(size * 0.65, size * 0.43),
                      painter: const _TicketMarkPainter(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (showText) ...[
          if (showIcon) SizedBox(width: size >= 64 ? AppSizes.s16 : AppSizes.s12),
          if (subtitle != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                wordmark,
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: p.textSecondary,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            )
          else
            wordmark,
        ],
      ],
    );
  }
}

class _TicketMarkPainter extends CustomPainter {
  const _TicketMarkPainter({this.isBackStub = false});

  final bool isBackStub;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = h * 0.18;
    final nr = h * 0.20;
    final cy = h * 0.5;

    final ticketPath = Path()
      ..moveTo(r, 0)
      ..lineTo(w - r, 0)
      ..arcToPoint(Offset(w, r), radius: Radius.circular(r))
      ..lineTo(w, cy - nr)
      ..arcToPoint(Offset(w, cy + nr), radius: Radius.circular(nr), clockwise: false)
      ..lineTo(w, h - r)
      ..arcToPoint(Offset(w - r, h), radius: Radius.circular(r))
      ..lineTo(r, h)
      ..arcToPoint(Offset(0, h - r), radius: Radius.circular(r))
      ..lineTo(0, cy + nr)
      ..arcToPoint(Offset(0, cy - nr), radius: Radius.circular(nr), clockwise: false)
      ..lineTo(0, r)
      ..arcToPoint(Offset(r, 0), radius: Radius.circular(r))
      ..close();

    if (isBackStub) {
      canvas.drawPath(
        ticketPath,
        Paint()..color = AppColors.accent.withValues(alpha: 0.42),
      );
      return;
    }

    // Bayangan halus di balik siluet tiket utama.
    canvas.save();
    canvas.translate(0, h * 0.08);
    canvas.drawPath(
      ticketPath,
      Paint()..color = AppColors.black.withValues(alpha: 0.24),
    );
    canvas.restore();

    // Badan tiket putih bersih.
    canvas.drawPath(ticketPath, Paint()..color = AppColors.white);

    // Garis sobekan putus-putus (perforasi) pemisah stub.
    final perfX = w * 0.67;
    final dashPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.48)
      ..strokeWidth = math.max(1.2, h * 0.062)
      ..strokeCap = StrokeCap.round;

    const dashCount = 3;
    final startY = h * 0.17;
    final endY = h * 0.83;
    final step = (endY - startY) / dashCount;
    for (var i = 0; i < dashCount; i++) {
      final y1 = startY + i * step + step * 0.12;
      final y2 = startY + (i + 1) * step - step * 0.28;
      canvas.drawLine(Offset(perfX, y1), Offset(perfX, y2), dashPaint);
    }

    // Bintang konser 4-sudut pada bagian utama tiket.
    final sx = w * 0.36;
    final ro = h * 0.26;
    final ctrl = h * 0.062;
    final starPath = Path()
      ..moveTo(sx, cy - ro)
      ..quadraticBezierTo(sx + ctrl, cy - ctrl, sx + ro, cy)
      ..quadraticBezierTo(sx + ctrl, cy + ctrl, sx, cy + ro)
      ..quadraticBezierTo(sx - ctrl, cy + ctrl, sx - ro, cy)
      ..quadraticBezierTo(sx - ctrl, cy - ctrl, sx, cy - ro)
      ..close();

    final starPaint = Paint()
      ..shader = AppColors.primaryGradient.createShader(
        Rect.fromCircle(center: Offset(sx, cy), radius: ro),
      );
    canvas.drawPath(starPath, starPaint);

    // Detail garis barcode di stub kanan.
    final barPaint = Paint()
      ..color = AppColors.secondary.withValues(alpha: 0.55)
      ..strokeWidth = math.max(1.15, h * 0.058)
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.78, h * 0.28), Offset(w * 0.78, h * 0.72), barPaint);
    canvas.drawLine(Offset(w * 0.85, h * 0.36), Offset(w * 0.85, h * 0.64), barPaint);
  }

  @override
  bool shouldRepaint(covariant _TicketMarkPainter oldDelegate) =>
      oldDelegate.isBackStub != isBackStub;
}
