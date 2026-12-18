import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../data/models/booking_item_model.dart';
import '../../data/models/booking_model.dart';

/// Desain tiket fisik dengan potongan setengah lingkaran di samping & garis putus-putus.
class ETicketCard extends StatelessWidget {
  const ETicketCard({
    super.key,
    required this.booking,
    required this.item,
    required this.ticketNumber,
  });

  final BookingModel booking;
  final BookingItemModel item;
  final int ticketNumber;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final concert = booking.concert;
    final isUsed = booking.status == BookingStatus.used;

    return ClipPath(
      clipper: const _TicketClipper(notchRadius: 16, notchPosition: 0.56),
      child: Container(
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: AppSizes.radius24,
          border: Border.all(color: p.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Bagian Atas: Poster + Info Konser
            SizedBox(
              height: 150,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppNetworkImage(url: concert.bannerUrl),
                  const DecoratedBox(
                    decoration: BoxDecoration(gradient: AppColors.posterOverlay),
                  ),
                  Positioned(
                    top: AppSizes.s12,
                    left: AppSizes.s16,
                    right: AppSizes.s16,
                    child: Row(
                      children: [
                        StatusBadge(
                          label: item.ticketCategory.name.toUpperCase(),
                          color: AppColors.secondary,
                          filled: true,
                          dense: true,
                        ),
                        const Spacer(),
                        StatusBadge(
                          label: isUsed ? 'SUDAH DIGUNAKAN' : 'TIKET #$ticketNumber',
                          color: isUsed ? AppColors.darkTextMuted : AppColors.accent,
                          filled: true,
                          dense: true,
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: AppSizes.s16,
                    right: AppSizes.s16,
                    bottom: AppSizes.s12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          concert.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleLarge.copyWith(color: AppColors.white),
                        ),
                        Gap.h4,
                        Text(
                          concert.artistLine,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Detail Pemegang & Venue
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.s20,
                AppSizes.s16,
                AppSizes.s20,
                AppSizes.s16,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _Field(label: 'PEMEGANG TIKET', value: item.holderName),
                      ),
                      Gap.w12,
                      Expanded(
                        child: _Field(
                          label: 'KODE BOOKING',
                          value: booking.bookingCode,
                          accent: true,
                          alignRight: true,
                        ),
                      ),
                    ],
                  ),
                  Gap.h16,
                  Row(
                    children: [
                      Expanded(
                        child: _Field(
                          label: 'TANGGAL',
                          value: DateFormatter.short(concert.startDate),
                        ),
                      ),
                      Gap.w12,
                      Expanded(
                        child: _Field(
                          label: 'WAKTU',
                          value: '${DateFormatter.time(concert.startDate)} WIB',
                          alignRight: true,
                        ),
                      ),
                    ],
                  ),
                  Gap.h16,
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: _Field(
                          label: 'VENUE',
                          value: '${concert.venue}, ${concert.city}',
                        ),
                      ),
                      Gap.w8,
                      Expanded(
                        child: _Field(
                          label: 'GATE',
                          value: item.gate ?? 'Gate 1',
                          alignRight: true,
                        ),
                      ),
                      Gap.w12,
                      Expanded(
                        child: _Field(
                          label: 'KURSI',
                          value: item.seat ?? 'Free',
                          alignRight: true,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Garis Potong Putus-putus
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.s24),
              child: CustomPaint(
                size: const Size(double.infinity, 1),
                painter: _DashedLinePainter(color: p.border),
              ),
            ),

            // Bagian Bawah: QR Code Scan Masuk
            Padding(
              padding: const EdgeInsets.all(AppSizes.s20),
              child: Column(
                children: [
                  Opacity(
                    opacity: isUsed ? 0.35 : 1,
                    child: Container(
                      padding: const EdgeInsets.all(AppSizes.s12),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: AppSizes.radius16,
                      ),
                      child: QrImageView(
                        data: item.qrCode,
                        size: 168,
                        backgroundColor: AppColors.white,
                      ),
                    ),
                  ),
                  Gap.h12,
                  Text(
                    item.qrCode,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: p.textSecondary,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Gap.h4,
                  Text(
                    isUsed
                        ? 'Tiket ini sudah dipindai di gate'
                        : 'Tunjukkan QR Code & KTP asli di pintu masuk',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall.copyWith(color: p.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.value,
    this.accent = false,
    this.alignRight = false,
  });

  final String label;
  final String value;
  final bool accent;
  final bool alignRight;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: p.textMuted,
            fontSize: 10,
            letterSpacing: 0.6,
          ),
        ),
        Gap.h4,
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.titleSmall.copyWith(
            color: accent ? AppColors.accent : p.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _TicketClipper extends CustomClipper<Path> {
  const _TicketClipper({required this.notchRadius, required this.notchPosition});

  final double notchRadius;
  final double notchPosition;

  @override
  Path getClip(Size size) {
    final y = size.height * notchPosition;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(AppSizes.r24)),
      );
    final cutouts = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, y), radius: notchRadius))
      ..addOval(Rect.fromCircle(center: Offset(size.width, y), radius: notchRadius));
    return Path.combine(PathOperation.difference, path, cutouts);
  }

  @override
  bool shouldReclip(covariant _TicketClipper oldClipper) =>
      oldClipper.notchRadius != notchRadius || oldClipper.notchPosition != notchPosition;
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4;
    const dash = 7.0;
    const gap = 5.0;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dash, 0), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) => oldDelegate.color != color;
}
