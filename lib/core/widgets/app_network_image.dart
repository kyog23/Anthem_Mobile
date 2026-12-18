import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import 'shimmer_box.dart';

/// Gambar network dengan cache + shimmer saat loading.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fallback = Container(
      width: width,
      height: height,
      color: p.surfaceAlt,
      alignment: Alignment.center,
      child: Icon(Icons.music_note_rounded, color: p.textMuted, size: 36),
    );
    final trimmed = url.trim();
    if (trimmed.isEmpty) {
      return ClipRRect(borderRadius: borderRadius, child: fallback);
    }
    return ClipRRect(
      borderRadius: borderRadius,
      child: CachedNetworkImage(
        imageUrl: trimmed,
        width: width,
        height: height,
        fit: fit,
        fadeInDuration: const Duration(milliseconds: 250),
        placeholder: (_, _) =>
            ShimmerBox(width: width, height: height, borderRadius: BorderRadius.zero),
        errorWidget: (_, _, _) => fallback,
      ),
    );
  }
}
