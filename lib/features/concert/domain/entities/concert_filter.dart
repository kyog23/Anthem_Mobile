enum ConcertSort {
  nearest('Tanggal Terdekat'),
  cheapest('Harga Termurah'),
  popular('Terpopuler');

  const ConcertSort(this.label);
  final String label;
}

/// Parameter filter list konser (diteruskan sebagai query string ke backend).
class ConcertFilter {
  const ConcertFilter({
    this.query = '',
    this.genre,
    this.city,
    this.openOnly = false,
    this.minPrice,
    this.maxPrice,
    this.dateFrom,
    this.dateTo,
    this.sort = ConcertSort.nearest,
  });

  final String query;
  final String? genre;
  final String? city;
  final bool openOnly;
  final int? minPrice;
  final int? maxPrice;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final ConcertSort sort;

  int get activeCount => [
        genre != null,
        city != null,
        minPrice != null || maxPrice != null,
        dateFrom != null || dateTo != null,
      ].where((e) => e).length;

  Map<String, dynamic> toQuery({String? categorySlug}) => {
        if (query.trim().isNotEmpty) 'q': query.trim(),
        if (categorySlug != null && categorySlug.isNotEmpty) 'category': categorySlug,
        if (city != null && city!.trim().isNotEmpty) 'city': city!.trim(),
        if (dateFrom != null) 'from': dateFrom!.toUtc().toIso8601String(),
        if (dateTo != null)
          'to': dateTo!.add(const Duration(days: 1)).toUtc().toIso8601String(),
        'sort': sort == ConcertSort.popular ? 'newest' : 'soonest',
        'page': 1,
        'limit': 50,
      };

  ConcertFilter copyWith({
    String? query,
    String? Function()? genre,
    String? Function()? city,
    bool? openOnly,
    int? Function()? minPrice,
    int? Function()? maxPrice,
    DateTime? Function()? dateFrom,
    DateTime? Function()? dateTo,
    ConcertSort? sort,
  }) =>
      ConcertFilter(
        query: query ?? this.query,
        genre: genre != null ? genre() : this.genre,
        city: city != null ? city() : this.city,
        openOnly: openOnly ?? this.openOnly,
        minPrice: minPrice != null ? minPrice() : this.minPrice,
        maxPrice: maxPrice != null ? maxPrice() : this.maxPrice,
        dateFrom: dateFrom != null ? dateFrom() : this.dateFrom,
        dateTo: dateTo != null ? dateTo() : this.dateTo,
        sort: sort ?? this.sort,
      );

  @override
  bool operator ==(Object other) =>
      other is ConcertFilter &&
      other.query == query &&
      other.genre == genre &&
      other.city == city &&
      other.openOnly == openOnly &&
      other.minPrice == minPrice &&
      other.maxPrice == maxPrice &&
      other.dateFrom == dateFrom &&
      other.dateTo == dateTo &&
      other.sort == sort;

  @override
  int get hashCode =>
      Object.hash(query, genre, city, openOnly, minPrice, maxPrice, dateFrom, dateTo, sort);
}
