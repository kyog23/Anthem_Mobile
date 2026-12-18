import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../mock/mock_data.dart';
import '../../data/models/concert_model.dart';
import '../../data/repositories/concert_repository_impl.dart';
import '../../data/repositories/concert_repository_mock.dart';
import '../../domain/entities/concert_filter.dart';
import '../../domain/repositories/concert_repository.dart';

final concertRepositoryProvider = Provider<ConcertRepository>((ref) {
  return Env.useMock ? ConcertRepositoryMock() : ConcertRepositoryImpl(ref.watch(dioClientProvider));
});

/// Daftar kategori event publik dari `/api/categories` (atau `MockData` saat mock).
final eventCategoriesProvider = FutureProvider<List<String>>((ref) async {
  final repo = ref.watch(concertRepositoryProvider);
  if (repo is ConcertRepositoryImpl) {
    try {
      final cats = await repo.getCategories();
      return ['Semua', ...cats.map((e) => e.name)];
    } catch (_) {
      return const ['Semua'];
    }
  }
  return MockData.genres;
});

/// Daftar kota dari `/api/venues` (atau `MockData.cities` saat mock).
final eventCitiesProvider = FutureProvider<List<String>>((ref) async {
  final repo = ref.watch(concertRepositoryProvider);
  if (repo is ConcertRepositoryImpl) {
    try {
      return await repo.getCities();
    } catch (_) {
      return const [];
    }
  }
  return MockData.cities;
});

/// Semua konser (dipakai Home untuk membagi section).
final allConcertsProvider = FutureProvider<List<ConcertModel>>((ref) {
  return ref.watch(concertRepositoryProvider).getConcerts();
});

/// List konser berdasarkan filter (halaman Explore / Open Ticket).
final concertListProvider = FutureProvider.family<List<ConcertModel>, ConcertFilter>((ref, filter) {
  return ref.watch(concertRepositoryProvider).getConcerts(filter);
});

final concertDetailProvider = FutureProvider.family<ConcertModel, String>((ref, id) {
  return ref.watch(concertRepositoryProvider).getConcertById(id);
});

/// Filter aktif di halaman Explore. Default: hanya yang sedang open ticket.
final exploreFilterProvider =
    NotifierProvider<ExploreFilterNotifier, ConcertFilter>(ExploreFilterNotifier.new);

class ExploreFilterNotifier extends Notifier<ConcertFilter> {
  @override
  ConcertFilter build() => const ConcertFilter(openOnly: true);

  void set(ConcertFilter filter) => state = filter;
  void setQuery(String q) => state = state.copyWith(query: q);
  void setGenre(String? genre) => state = state.copyWith(genre: () => genre);
  void setSort(ConcertSort sort) => state = state.copyWith(sort: sort);
  void setOpenOnly(bool v) => state = state.copyWith(openOnly: v);

  void reset() => state = ConcertFilter(openOnly: state.openOnly, query: state.query);
}

/// Genre terpilih di chip Home. `null` = Semua.
final homeGenreProvider = NotifierProvider<HomeGenreNotifier, String?>(HomeGenreNotifier.new);

class HomeGenreNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? genre) => state = genre;
}
