import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../constants/app_sizes.dart';
import '../theme/app_palette.dart';

/// Skeleton loading dengan efek shimmer.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius = AppSizes.radius16,
  });

  final double? width;
  final double? height;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Shimmer.fromColors(
      baseColor: p.shimmerBase,
      highlightColor: p.shimmerHighlight,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: p.shimmerBase, borderRadius: borderRadius),
      ),
    );
  }
}

/// Skeleton untuk list card konser.
class ShimmerList extends StatelessWidget {
  const ShimmerList({super.key, this.count = 4, this.itemHeight = 120});

  final int count;
  final double itemHeight;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSizes.pagePadding),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: count,
      separatorBuilder: (_, _) => Gap.h16,
      itemBuilder: (_, _) => ShimmerBox(height: itemHeight),
    );
  }
}
