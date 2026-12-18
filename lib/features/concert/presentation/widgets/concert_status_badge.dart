import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../data/models/concert_model.dart';

/// Badge status konser dengan warna & ikon yang konsisten.
class ConcertStatusBadge extends StatelessWidget {
  const ConcertStatusBadge({
    super.key,
    required this.status,
    this.filled = true,
    this.dense = false,
  });

  final ConcertStatus status;
  final bool filled;
  final bool dense;

  static (Color, IconData) styleOf(ConcertStatus status) => switch (status) {
        ConcertStatus.open => (AppColors.success, Icons.confirmation_number_rounded),
        ConcertStatus.sellingFast => (AppColors.warning, Icons.local_fire_department_rounded),
        ConcertStatus.comingSoon => (AppColors.accent, Icons.schedule_rounded),
        ConcertStatus.soldOut => (AppColors.error, Icons.block_rounded),
        ConcertStatus.closed => (AppColors.darkTextMuted, Icons.lock_outline_rounded),
      };

  @override
  Widget build(BuildContext context) {
    final (color, icon) = styleOf(status);
    return StatusBadge(
      label: status.label,
      color: color,
      icon: icon,
      filled: filled,
      dense: dense,
    );
  }
}
