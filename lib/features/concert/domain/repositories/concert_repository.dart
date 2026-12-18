import '../../data/models/concert_model.dart';
import '../entities/concert_filter.dart';

abstract interface class ConcertRepository {
  Future<List<ConcertModel>> getConcerts([ConcertFilter filter = const ConcertFilter()]);

  Future<ConcertModel> getConcertById(String id);
}
