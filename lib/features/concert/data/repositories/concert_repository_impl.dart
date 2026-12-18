import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/concert_filter.dart';
import '../../domain/repositories/concert_repository.dart';
import '../models/concert_model.dart';

/// Implementasi Katalog Event untuk backend Aftertix (`/api/events`, `/api/categories`, `/api/venues`).
class ConcertRepositoryImpl implements ConcertRepository {
  ConcertRepositoryImpl(this._client);

  final DioClient _client;
  final Map<String, String> _slugById = {};
  final Map<String, String> _categorySlugByName = {};

  @override
  Future<List<ConcertModel>> getConcerts([ConcertFilter filter = const ConcertFilter()]) async {
    String? categorySlug;
    if (filter.genre != null && filter.genre!.isNotEmpty) {
      categorySlug = _categorySlugByName[filter.genre] ??
          filter.genre!.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    }

    final res = await _client.get(
      ApiEndpoints.events,
      query: filter.toQuery(categorySlug: categorySlug),
    );

    final List<dynamic> rawList;
    if (res is Map && res['data'] is List) {
      rawList = res['data'] as List<dynamic>;
    } else if (res is List) {
      rawList = res;
    } else {
      rawList = const [];
    }

    var list = rawList
        .whereType<Map>()
        .map((e) => ConcertModel.fromPublicEventCard(Map<String, dynamic>.from(e)))
        .toList();

    for (final c in list) {
      if (c.id.isNotEmpty && c.slug.isNotEmpty) {
        _slugById[c.id] = c.slug;
      }
      if (c.genre.isNotEmpty && c.categorySlug.isNotEmpty) {
        _categorySlugByName[c.genre] = c.categorySlug;
      }
    }

    // Filter tambahan sisi client untuk parameter yang tidak tersedia di query server.
    if (filter.openOnly) {
      list = list.where((c) => c.status.canBuy).toList();
    }
    if (filter.minPrice != null) {
      list = list.where((c) => c.minPrice >= filter.minPrice!).toList();
    }
    if (filter.maxPrice != null) {
      list = list.where((c) => c.minPrice <= filter.maxPrice!).toList();
    }
    if (filter.sort == ConcertSort.cheapest) {
      list.sort((a, b) => a.minPrice.compareTo(b.minPrice));
    }

    return list;
  }

  @override
  Future<ConcertModel> getConcertById(String id) async {
    final slug = _slugById[id] ?? id;
    final res = await _client.get(ApiEndpoints.eventDetail(slug));
    final map = res is Map ? Map<String, dynamic>.from(res) : const <String, dynamic>{};
    final concert = ConcertModel.fromPublicEventDetail(map);
    if (concert.id.isNotEmpty && concert.slug.isNotEmpty) {
      _slugById[concert.id] = concert.slug;
    }
    return concert;
  }

  Future<List<({String name, String slug})>> getCategories() async {
    final res = await _client.get(ApiEndpoints.categories);
    if (res is! List) return const [];
    final items = <({String name, String slug})>[];
    for (final raw in res.whereType<Map>()) {
      final name = (raw['name'] as String?)?.trim() ?? '';
      final slug = (raw['slug'] as String?)?.trim() ?? '';
      if (name.isNotEmpty && slug.isNotEmpty) {
        _categorySlugByName[name] = slug;
        items.add((name: name, slug: slug));
      }
    }
    return items;
  }

  Future<List<String>> getCities() async {
    final res = await _client.get(ApiEndpoints.venues);
    if (res is! List) return const [];
    final cities = <String>{};
    for (final raw in res.whereType<Map>()) {
      final city = (raw['city'] as String?)?.trim() ?? '';
      if (city.isNotEmpty) cities.add(city);
    }
    return cities.toList()..sort();
  }
}
