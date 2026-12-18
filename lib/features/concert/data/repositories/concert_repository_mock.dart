import '../../../../core/config/env.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../mock/mock_database.dart';
import '../../domain/entities/concert_filter.dart';
import '../../domain/repositories/concert_repository.dart';
import '../models/concert_model.dart';

class ConcertRepositoryMock implements ConcertRepository {
  ConcertRepositoryMock([MockDatabase? db]) : _db = db ?? MockDatabase.instance;

  final MockDatabase _db;

  @override
  Future<List<ConcertModel>> getConcerts([ConcertFilter filter = const ConcertFilter()]) async {
    await Future<void>.delayed(Env.mockDelay);
    final q = filter.query.trim().toLowerCase();

    var list = _db.concerts.where((c) {
      if (filter.openOnly && !c.status.canBuy) return false;
      if (filter.genre != null && c.genre != filter.genre) return false;
      if (filter.city != null && c.city != filter.city) return false;
      if (filter.minPrice != null && c.minPrice < filter.minPrice!) return false;
      if (filter.maxPrice != null && c.minPrice > filter.maxPrice!) return false;
      if (filter.dateFrom != null && c.startDate.isBefore(filter.dateFrom!)) return false;
      if (filter.dateTo != null && c.startDate.isAfter(filter.dateTo!)) return false;
      if (q.isNotEmpty) {
        final haystack = '${c.title} ${c.artists.join(' ')} ${c.city} ${c.venue} ${c.genre}'
            .toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList();

    switch (filter.sort) {
      case ConcertSort.nearest:
        list.sort((a, b) => a.startDate.compareTo(b.startDate));
      case ConcertSort.cheapest:
        list.sort((a, b) => a.minPrice.compareTo(b.minPrice));
      case ConcertSort.popular:
        list.sort((a, b) => b.popularity.compareTo(a.popularity));
    }
    return list;
  }

  @override
  Future<ConcertModel> getConcertById(String id) async {
    await Future<void>.delayed(Env.mockDelay);
    return _db.concerts.firstWhere(
      (c) => c.id == id,
      orElse: () => throw const ApiException('Konser tidak ditemukan', statusCode: 404),
    );
  }
}
