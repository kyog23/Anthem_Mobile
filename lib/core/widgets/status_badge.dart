import 'package:flutter/material.dart';

import '../constants/app_sizes.dart';
import '../constants/app_text_styles.dart';

/// Badge kecil berwarna (status konser, status booking, dll).
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.filled = false,
    this.dense = false,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final bool filled;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : color;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? AppSizes.s8 : AppSizes.s12,
        vertical: dense ? 3 : AppSizes.s6,
      ),
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: 0.15),
        borderRadius: AppSizes.radiusFull,
        border: Border.all(color: color.withValues(alpha: filled ? 0 : 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dense ? 11 : 13, color: fg),
            const SizedBox(width: AppSizes.s4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  (dense ? AppTextStyles.labelSmall : AppTextStyles.labelSmall.copyWith(fontSize: 12))
                      .copyWith(color: fg, letterSpacing: 0.4),
            ),
          ),
        ],
      ),
    );
  }
}
