/// Path aset lokal. Taruh file di folder `assets/`.
abstract final class AppAssets {
  static const String imagesDir = 'assets/images';
  static const String iconsDir = 'assets/icons';

  /// Gambar placeholder (network) untuk mock data.
  static String poster(String seed, {int w = 800, int h = 1000}) =>
      'https://picsum.photos/seed/$seed/$w/$h';

  static String avatar(String seed) => 'https://i.pravatar.cc/300?u=$seed';

  static const String venueMap =
      'https://images.unsplash.com/photo-1540039155733-5bb30b53aa14?w=1000';
}
