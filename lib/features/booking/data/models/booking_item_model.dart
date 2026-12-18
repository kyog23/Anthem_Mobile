import '../../../concert/data/models/ticket_category_model.dart';

/// Satu tiket di dalam booking (1 orang = 1 item).
class BookingItemModel {
  const BookingItemModel({
    required this.id,
    required this.ticketCategory,
    required this.holderName,
    required this.holderIdNumber,
    required this.qrCode,
    this.seat,
    this.gate,
  });

  final String id;
  final TicketCategoryModel ticketCategory;
  final String holderName;
  final String holderIdNumber;
  final String qrCode;
  final String? seat;
  final String? gate;

  factory BookingItemModel.fromJson(Map<String, dynamic> json) => BookingItemModel(
        id: json['id'] as String,
        ticketCategory:
            TicketCategoryModel.fromJson(json['ticket_category'] as Map<String, dynamic>),
        holderName: json['holder_name'] as String,
        holderIdNumber: json['holder_id_number'] as String,
        qrCode: json['qr_code'] as String,
        seat: json['seat'] as String?,
        gate: json['gate'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'ticket_category': ticketCategory.toJson(),
        'holder_name': holderName,
        'holder_id_number': holderIdNumber,
        'qr_code': qrCode,
        'seat': seat,
        'gate': gate,
      };
}
