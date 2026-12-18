import 'package:anthem_mobile/core/config/env.dart';
import 'package:anthem_mobile/core/constants/api_endpoints.dart';
import 'package:anthem_mobile/core/network/api_exception.dart';
import 'package:anthem_mobile/features/auth/data/models/user_model.dart';
import 'package:anthem_mobile/features/booking/domain/entities/create_booking_request.dart';
import 'package:anthem_mobile/features/concert/data/models/concert_model.dart';
import 'package:anthem_mobile/features/concert/domain/entities/concert_filter.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Backend Aftertix Configuration & DTO Mapping', () {
    test('Env points to Railway production backend with mock disabled', () {
      expect(Env.useMock, isFalse);
      expect(Env.baseUrl, 'https://aftertix-backend-production.up.railway.app');
      expect(ApiEndpoints.login, '/api/auth/login');
      expect(ApiEndpoints.register, '/api/auth/register');
      expect(ApiEndpoints.authMe, '/api/auth/me');
      expect(ApiEndpoints.profileMe, '/api/profile/me');
      expect(ApiEndpoints.events, '/api/events');
      expect(ApiEndpoints.eventDetail('aftertix-live'), '/api/events/aftertix-live');
      expect(ApiEndpoints.orders, '/api/orders');
      expect(ApiEndpoints.payOrder('ord-1'), '/api/orders/ord-1/pay');
      expect(ApiEndpoints.tickets, '/api/tickets');
    });

    test('ApiException parses backend dto.APIError {"error": "..."}', () {
      final ex = ApiException.fromDio(
        DioException(
          requestOptions: RequestOptions(path: '/api/auth/me'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/api/auth/me'),
            statusCode: 401,
            data: {'error': 'Token ga ketemu'},
          ),
        ),
      );
      expect(ex.statusCode, 401);
      expect(ex.message, 'Token ga ketemu');
    });

    test('UserModel parses dto.AccountResponse with iat and nullable avatar', () {
      final user = UserModel.fromJson({
        'id': 'u-1',
        'full_name': 'Budi Santoso',
        'email': 'budi@example.com',
        'role': 'user',
        'iat': 1700000000,
        'exp': 1700086400,
        'avatar_url': '',
      });
      expect(user.id, 'u-1');
      expect(user.fullName, 'Budi Santoso');
      expect(user.avatarUrl, isNull);
      expect(user.role, 'user');
      expect(user.initials, 'BS');
    });

    test('ConcertModel.fromPublicEventCard handles nullable banner_url & min_price', () {
      final card = ConcertModel.fromPublicEventCard({
        'id': 'e-1',
        'slug': 'aftertix-live-jakarta',
        'title': 'Aftertix Live Jakarta',
        'banner_url': null,
        'start_at': '2030-05-18T19:00:00+07:00',
        'end_at': '2030-05-18T22:00:00+07:00',
        'min_price': null,
        'category': {'name': 'Konser', 'slug': 'konser'},
        'venue': {'name': 'GBK', 'city': 'Jakarta'},
      });
      expect(card.routeKey, 'aftertix-live-jakarta');
      expect(card.bannerUrl, '');
      expect(card.minPrice, 0);
      expect(card.status, ConcertStatus.comingSoon);
      expect(card.genre, 'Konser');
      expect(card.venue, 'GBK');
      expect(card.city, 'Jakarta');
    });

    test('ConcertModel.fromPublicEventDetail parses nested event, artists, tickets', () {
      final detail = ConcertModel.fromPublicEventDetail({
        'event': {
          'id': 'e-1',
          'slug': 'aftertix-live-jakarta',
          'title': 'Aftertix Live Jakarta',
          'description': 'Konser spektakuler',
          'banner_url': 'https://example.com/banner.jpg',
          'start_at': '2030-05-18T19:00:00+07:00',
          'end_at': '2030-05-18T22:00:00+07:00',
          'category': {'name': 'Pop', 'slug': 'pop'},
          'venue': {
            'name': 'GBK',
            'city': 'Jakarta',
            'address': 'Senayan',
            'latitude': -6.2186,
            'longitude': 106.8026,
          },
        },
        'artists': [
          {'id': 'a-2', 'name': 'Opener Band', 'is_headliner': false},
          {'id': 'a-1', 'name': 'Main Star', 'is_headliner': true},
        ],
        'images': [],
        'schedules': [],
        'tickets': [
          {
            'id': 't-1',
            'name': 'Festival',
            'description': 'Standing',
            'price': 350000,
            'remaining': 50,
            'max_per_order': 4,
            'is_seated': false,
            'sale_status': 'on_sale',
          },
          {
            'id': 't-2',
            'name': 'VIP Seated',
            'description': 'Seated',
            'price': 900000,
            'remaining': 10,
            'max_per_order': 2,
            'is_seated': true,
            'sale_status': 'on_sale',
          },
        ],
      });

      expect(detail.artists.first, 'Main Star');
      expect(detail.status, ConcertStatus.open);
      expect(detail.minPrice, 350000);
      expect(detail.ticketCategories.length, 2);
      expect(detail.ticketCategories[0].isAvailable, isTrue);
      expect(detail.ticketCategories[1].isAvailable, isFalse); // seated not supported
    });

    test('ConcertFilter.toQuery produces valid backend sort & date parameters', () {
      final query = const ConcertFilter(
        query: 'jazz',
        city: 'Jakarta',
        sort: ConcertSort.cheapest,
      ).toQuery(categorySlug: 'jazz-music');

      expect(query['q'], 'jazz');
      expect(query['category'], 'jazz-music');
      expect(query['city'], 'Jakarta');
      expect(query['sort'], 'soonest');
    });

    test('CreateBookingRequest.toOrderJson matches dto.CreateOrderRequest', () {
      final req = const CreateBookingRequest(
        concertId: 'e-1',
        ticketCategoryId: 'tt-uuid-1',
        holders: [
          TicketHolder(name: 'Raka', idNumber: '3171011205980001'),
          TicketHolder(name: 'Salsa', idNumber: '3171011205980002'),
        ],
      );
      expect(req.toOrderJson(), {
        'items': [
          {'ticket_type_id': 'tt-uuid-1', 'quantity': 2},
        ],
      });
    });
  });
}
