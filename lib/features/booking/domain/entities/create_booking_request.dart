import '../../../concert/data/models/concert_model.dart';
import '../../../concert/data/models/ticket_category_model.dart';

/// Data pemegang tiket yang diisi user saat membeli tiket.
class TicketHolder {
  const TicketHolder({required this.name, required this.idNumber});

  final String name;
  final String idNumber;

  Map<String, dynamic> toJson() => {'holder_name': name, 'holder_id_number': idNumber};
}

/// Request pembuatan order/booking (`POST /api/orders`).
class CreateBookingRequest {
  const CreateBookingRequest({
    required this.concertId,
    required this.ticketCategoryId,
    required this.holders,
    this.concert,
    this.ticketCategory,
  });

  final String concertId;
  final String ticketCategoryId;
  final List<TicketHolder> holders;
  final ConcertModel? concert;
  final TicketCategoryModel? ticketCategory;

  int get quantity => holders.length;

  /// Payload untuk backend Aftertix `POST /api/orders` (`dto.CreateOrderRequest`).
  Map<String, dynamic> toOrderJson() => {
        'items': [
          {
            'ticket_type_id': ticketCategoryId,
            'quantity': quantity,
          },
        ],
      };

  Map<String, dynamic> toJson() => {
        'concert_id': concertId,
        'ticket_category_id': ticketCategoryId,
        'quantity': quantity,
        'holders': holders.map((e) => e.toJson()).toList(),
      };
}
