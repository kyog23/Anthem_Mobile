import '../features/auth/data/models/user_model.dart';
import '../features/concert/data/models/concert_model.dart';
import '../features/concert/data/models/ticket_category_model.dart';
import '../features/notification/data/models/notification_model.dart';
import '../features/payment/data/models/payment_method_model.dart';

/// Data dummy untuk pengembangan sebelum backend Golang siap.
abstract final class MockData {
  static String _img(String id) =>
      'https://images.unsplash.com/photo-$id?w=900&q=80&auto=format&fit=crop';

  static const List<String> genres = [
    'Semua',
    'Pop',
    'Rock',
    'Jazz',
    'K-Pop',
    'EDM',
    'Indie',
    'Hip-Hop',
  ];

  static const List<String> cities = [
    'Jakarta',
    'Tangerang',
    'Bandung',
    'Yogyakarta',
    'Surabaya',
    'Bali',
    'Malang',
  ];

  static final UserModel demoUser = UserModel(
    id: 'usr_demo',
    fullName: 'Raka Pratama',
    email: 'demo@aftertix.id',
    phone: '081234567890',
    avatarUrl: 'https://i.pravatar.cc/300?u=aftertix-demo',
    createdAt: DateTime(2026, 1, 12),
  );

  static const String demoPassword = 'password123';

  static List<TicketCategoryModel> _categories(
    String concertId,
    int base, {
    double sold = 0.5,
  }) {
    final defs = <(String, String, double, int, List<String>)>[
      ('Festival', 'Area berdiri dekat panggung', 1.0, 3000, ['Free standing', 'Akses food court']),
      ('CAT 3', 'Tribun samping, kursi bernomor', 1.3, 2000, ['Kursi bernomor', 'View samping']),
      ('CAT 1', 'Tribun tengah, view terbaik', 1.9, 1200, ['Kursi bernomor', 'View tengah']),
      (
        'VIP',
        'Area VIP + jalur masuk khusus',
        3.2,
        400,
        ['Fast lane entry', 'Merchandise eksklusif', 'Lounge VIP'],
      ),
      (
        'VVIP',
        'Barisan terdepan + meet & greet',
        5.5,
        120,
        ['Baris terdepan', 'Meet & greet', 'Soundcheck party', 'Signed poster'],
      ),
    ];
    var i = 0;
    return defs.map((d) {
      i++;
      final quota = d.$4;
      final ratio = (sold + i * 0.07).clamp(0.0, 1.0);
      final remaining = (quota * (1 - ratio)).round();
      return TicketCategoryModel(
        id: '${concertId}_cat$i',
        concertId: concertId,
        name: d.$1,
        description: d.$2,
        price: ((base * d.$3) / 1000).round() * 1000,
        quota: quota,
        remaining: sold >= 1 ? 0 : remaining,
        maxPerUser: 4,
        benefits: d.$5,
      );
    }).toList();
  }

  static const List<String> _defaultTerms = [
    'Tiket yang sudah dibeli tidak dapat dikembalikan (non-refundable).',
    '1 akun maksimal membeli 4 tiket per konser.',
    'Nama pemegang tiket harus sesuai KTP / identitas resmi.',
    'Penukaran tiket dilakukan dengan menunjukkan QR Code di gate.',
    'Dilarang membawa makanan, minuman, dan senjata tajam.',
  ];

  static ConcertModel _concert({
    required String id,
    required String title,
    required List<String> artists,
    required String genre,
    required String imageId,
    required String bannerId,
    required String venue,
    required String city,
    required String address,
    required int daysFromNow,
    required ConcertStatus status,
    required int basePrice,
    double sold = 0.5,
    bool featured = false,
    int popularity = 50,
    String? description,
  }) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day, 19).add(Duration(days: daysFromNow));
    final cats = _categories(id, basePrice, sold: status == ConcertStatus.soldOut ? 1 : sold);
    final total = cats.fold<int>(0, (s, c) => s + c.quota);
    final remaining = cats.fold<int>(0, (s, c) => s + c.remaining);
    return ConcertModel(
      id: id,
      title: title,
      artists: artists,
      genre: genre,
      description: description ??
          'Bersiaplah untuk malam yang tak terlupakan! $title menghadirkan ${artists.join(", ")} '
              'dalam satu panggung megah dengan tata cahaya spektakuler, sound system kelas dunia, '
              'dan pengalaman konser yang imersif. Ajak teman-temanmu dan jadilah bagian dari '
              'momen paling epik tahun ini.',
      posterUrl: _img(imageId),
      bannerUrl: _img(bannerId),
      venue: venue,
      city: city,
      address: address,
      latitude: -6.2,
      longitude: 106.8,
      startDate: start,
      endDate: start.add(const Duration(hours: 4)),
      saleStart: status == ConcertStatus.comingSoon
          ? now.add(Duration(days: (daysFromNow / 3).round(), hours: 5))
          : now.subtract(const Duration(days: 10)),
      saleEnd: start.subtract(const Duration(days: 1)),
      status: status,
      minPrice: cats.first.price,
      totalQuota: total,
      remainingQuota: remaining,
      ticketCategories: cats,
      terms: _defaultTerms,
      isFeatured: featured,
      popularity: popularity,
    );
  }

  static List<ConcertModel> concerts() => [
        _concert(
          id: 'c001',
          title: 'Neon Dreams Festival 2027',
          artists: ['DJ Aurora', 'Pulse Theory', 'Kaleido'],
          genre: 'EDM',
          imageId: '1470229722913-7c0e2dbbafd3',
          bannerId: '1492684223066-81342ee5ff30',
          venue: 'JIExpo Kemayoran',
          city: 'Jakarta',
          address: 'Jl. Benyamin Sueb, Kemayoran, Jakarta Pusat',
          daysFromNow: 45,
          status: ConcertStatus.open,
          basePrice: 650000,
          sold: 0.45,
          featured: true,
          popularity: 95,
        ),
        _concert(
          id: 'c002',
          title: 'Seoul Wave Live in Jakarta',
          artists: ['STELLAR', 'NOVA9'],
          genre: 'K-Pop',
          imageId: '1501386761578-eac5c94b800a',
          bannerId: '1514525253161-7a46d19cd819',
          venue: 'ICE BSD City',
          city: 'Tangerang',
          address: 'Jl. BSD Grand Boulevard, Pagedangan, Tangerang',
          daysFromNow: 30,
          status: ConcertStatus.sellingFast,
          basePrice: 1250000,
          sold: 0.78,
          featured: true,
          popularity: 99,
        ),
        _concert(
          id: 'c003',
          title: 'Jazz Under The Stars',
          artists: ['Laras Quartet', 'Benny & The Blue', 'Sora Ensemble'],
          genre: 'Jazz',
          imageId: '1415201364774-f6f0bb35f28f',
          bannerId: '1511192336575-5a79af67a629',
          venue: 'Garuda Wisnu Kencana',
          city: 'Bali',
          address: 'Jl. Raya Uluwatu, Ungasan, Badung, Bali',
          daysFromNow: 60,
          status: ConcertStatus.open,
          basePrice: 550000,
          sold: 0.3,
          featured: true,
          popularity: 80,
        ),
        _concert(
          id: 'c004',
          title: 'Pop Galaxy Concert',
          artists: ['Nadira', 'The Skyline', 'Ari Lazuardi'],
          genre: 'Pop',
          imageId: '1493225457124-a3eb161ffa5f',
          bannerId: '1459749411175-04bf5292ceea',
          venue: 'Stadion Utama GBK',
          city: 'Jakarta',
          address: 'Jl. Pintu Satu Senayan, Jakarta Pusat',
          daysFromNow: 21,
          status: ConcertStatus.sellingFast,
          basePrice: 750000,
          sold: 0.82,
          popularity: 92,
        ),
        _concert(
          id: 'c005',
          title: 'Rock Nation Tour',
          artists: ['Iron Kaldera', 'Voltage', 'Serigala Malam'],
          genre: 'Rock',
          imageId: '1524368535928-5b5e00ddc76b',
          bannerId: '1429962714451-bb934ecdc4ec',
          venue: 'Lapangan Gasibu',
          city: 'Bandung',
          address: 'Jl. Diponegoro, Bandung, Jawa Barat',
          daysFromNow: 38,
          status: ConcertStatus.open,
          basePrice: 450000,
          sold: 0.4,
          popularity: 75,
        ),
        _concert(
          id: 'c006',
          title: 'Senandung Senja',
          artists: ['Teduh Kala', 'Rintik Sendu', 'Arunika'],
          genre: 'Indie',
          imageId: '1516450360452-9312f5e86fc7',
          bannerId: '1506157786151-b8491531f063',
          venue: 'Candi Prambanan',
          city: 'Yogyakarta',
          address: 'Jl. Raya Solo - Yogyakarta, Sleman',
          daysFromNow: 52,
          status: ConcertStatus.open,
          basePrice: 350000,
          sold: 0.25,
          popularity: 70,
        ),
        _concert(
          id: 'c007',
          title: 'Hip-Hop Block Party',
          artists: ['MC Garuda', 'Lyrikal', 'Southside Kids'],
          genre: 'Hip-Hop',
          imageId: '1533174072545-7a4b6ad7a6c3',
          bannerId: '1574391884720-bbc3740c59d1',
          venue: 'Istora Senayan',
          city: 'Jakarta',
          address: 'Jl. Pintu Satu Senayan, Jakarta Pusat',
          daysFromNow: 27,
          status: ConcertStatus.open,
          basePrice: 400000,
          sold: 0.55,
          popularity: 68,
        ),
        _concert(
          id: 'c008',
          title: 'Bass Drop Arena',
          artists: ['KRNL', 'Mira Volt', 'Echo Chamber'],
          genre: 'EDM',
          imageId: '1508700115892-45ecd05ae2ad',
          bannerId: '1470229722913-7c0e2dbbafd3',
          venue: 'Grand City Convex',
          city: 'Surabaya',
          address: 'Jl. Walikota Mustajab, Surabaya',
          daysFromNow: 75,
          status: ConcertStatus.comingSoon,
          basePrice: 500000,
          sold: 0,
          popularity: 85,
        ),
        _concert(
          id: 'c009',
          title: 'Symphony of Legends',
          artists: ['Jakarta City Philharmonic', 'Maestro Adi'],
          genre: 'Jazz',
          imageId: '1465847899084-d164df4dedc6',
          bannerId: '1507838153414-b4b713384a76',
          venue: 'Jakarta International Stadium',
          city: 'Jakarta',
          address: 'Jl. RE Martadinata, Tanjung Priok, Jakarta Utara',
          daysFromNow: 90,
          status: ConcertStatus.comingSoon,
          basePrice: 600000,
          sold: 0,
          popularity: 60,
        ),
        _concert(
          id: 'c010',
          title: 'Akustik Kopi Malam',
          artists: ['Senar Kayu', 'Lentera'],
          genre: 'Indie',
          imageId: '1511671782779-c97d3d27a1d4',
          bannerId: '1516450360452-9312f5e86fc7',
          venue: 'Malang Creative Center',
          city: 'Malang',
          address: 'Jl. A. Yani Utara, Malang',
          daysFromNow: 14,
          status: ConcertStatus.soldOut,
          basePrice: 200000,
          popularity: 55,
        ),
      ];

  static const List<PaymentMethodModel> paymentMethods = [
    PaymentMethodModel(code: 'bca_va', name: 'BCA Virtual Account', type: PaymentType.va, fee: 4000, brandColor: '005EB8'),
    PaymentMethodModel(code: 'bni_va', name: 'BNI Virtual Account', type: PaymentType.va, fee: 4000, brandColor: 'F15A23'),
    PaymentMethodModel(code: 'bri_va', name: 'BRI Virtual Account', type: PaymentType.va, fee: 4000, brandColor: '00529C'),
    PaymentMethodModel(code: 'mandiri_va', name: 'Mandiri Virtual Account', type: PaymentType.va, fee: 4000, brandColor: '003D79'),
    PaymentMethodModel(code: 'gopay', name: 'GoPay', type: PaymentType.ewallet, fee: 2500, brandColor: '00AED6'),
    PaymentMethodModel(code: 'ovo', name: 'OVO', type: PaymentType.ewallet, fee: 2500, brandColor: '4C3494'),
    PaymentMethodModel(code: 'dana', name: 'DANA', type: PaymentType.ewallet, fee: 2500, brandColor: '118EEA'),
    PaymentMethodModel(code: 'shopeepay', name: 'ShopeePay', type: PaymentType.ewallet, fee: 2500, brandColor: 'EE4D2D'),
    PaymentMethodModel(code: 'qris', name: 'QRIS (Semua E-Wallet & M-Banking)', type: PaymentType.qris, fee: 1500, brandColor: 'E31E52'),
    PaymentMethodModel(code: 'card', name: 'Visa / Mastercard / JCB', type: PaymentType.card, fee: 6500, brandColor: '1A1F71'),
  ];

  static List<NotificationModel> notifications() {
    final now = DateTime.now();
    return [
      NotificationModel(
        id: 'n1',
        title: '🔥 Seoul Wave hampir sold out!',
        body: 'Tiket CAT 1 tersisa kurang dari 10%. Amankan kursimu sekarang sebelum kehabisan.',
        type: NotificationType.promo,
        createdAt: now.subtract(const Duration(minutes: 25)),
      ),
      NotificationModel(
        id: 'n2',
        title: 'Pembayaran berhasil',
        body: 'Pembayaran untuk Pop Galaxy Concert sudah kami terima. E-ticket sudah tersedia.',
        type: NotificationType.payment,
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      NotificationModel(
        id: 'n3',
        title: 'Voucher AFTERTIX10 untukmu 🎁',
        body: 'Diskon 10% hingga Rp 100.000 untuk semua konser. Berlaku sampai akhir bulan.',
        type: NotificationType.promo,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      NotificationModel(
        id: 'n4',
        title: 'Pengingat konser',
        body: 'Pop Galaxy Concert tinggal 3 minggu lagi. Jangan lupa siapkan e-ticket & KTP.',
        type: NotificationType.reminder,
        createdAt: now.subtract(const Duration(days: 2)),
        isRead: true,
      ),
      NotificationModel(
        id: 'n5',
        title: 'Selamat datang di Aftertix!',
        body: 'Temukan konser favoritmu dan beli tiket dengan aman, cepat, dan anti calo.',
        type: NotificationType.info,
        createdAt: now.subtract(const Duration(days: 6)),
        isRead: true,
      ),
    ];
  }

  /// Kode promo mock: kode -> (persentase, potongan maksimal / nominal).
  static const Map<String, (double, int)> promoCodes = {
    'AFTERTIX10': (0.10, 100000),
    'NEON50': (0, 50000),
  };
}
