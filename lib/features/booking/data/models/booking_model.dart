import '../../../concert/data/models/concert_model.dart';
import '../../../payment/data/models/payment_method_model.dart';
import 'booking_item_model.dart';

enum BookingStatus {
  pending('pending', 'Menunggu Pembayaran'),
  paid('paid', 'Aktif'),
  used('used', 'Selesai'),
  expired('expired', 'Kedaluwarsa'),
  cancelled('cancelled', 'Dibatalkan');

  const BookingStatus(this.value, this.label);

  final String value;
  final String label;

  static BookingStatus fromValue(String? v) =>
      BookingStatus.values.firstWhere((e) => e.value == v, orElse: () => BookingStatus.pending);
}

class BookingModel {
  const BookingModel({
    required this.id,
    required this.bookingCode,
    required this.userId,
    required this.concert,
    required this.items,
    required this.subtotal,
    required this.serviceFee,
    required this.tax,
    required this.discount,
    required this.total,
    required this.status,
    required this.createdAt,
    this.paymentMethod,
    this.paymentDeadline,
    this.paymentCode,
    this.paidAt,
  });

  final String id;
  final String bookingCode;
  final String userId;
  final ConcertModel concert;
  final List<BookingItemModel> items;
  final int subtotal;
  final int serviceFee;
  final int tax;
  final int discount;
  final int total;
  final BookingStatus status;
  final DateTime createdAt;
  final PaymentMethodModel? paymentMethod;
  final DateTime? paymentDeadline;

  /// Nomor VA / payload QRIS / deeplink e-wallet dari payment gateway.
  final String? paymentCode;
  final DateTime? paidAt;

  int get quantity => items.length;
  String get categoryName => items.isEmpty ? '-' : items.first.ticketCategory.name;

  factory BookingModel.fromJson(Map<String, dynamic> json) => BookingModel(
        id: json['id'] as String,
        bookingCode: json['booking_code'] as String,
        userId: json['user_id'] as String,
        concert: ConcertModel.fromJson(json['concert'] as Map<String, dynamic>),
        items: (json['items'] as List<dynamic>)
            .map((e) => BookingItemModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        subtotal: (json['subtotal'] as num).toInt(),
        serviceFee: (json['service_fee'] as num).toInt(),
        tax: (json['tax'] as num).toInt(),
        discount: (json['discount'] as num? ?? 0).toInt(),
        total: (json['total'] as num).toInt(),
        status: BookingStatus.fromValue(json['status'] as String?),
        createdAt: DateTime.parse(json['created_at'] as String),
        paymentMethod: json['payment_method'] == null
            ? null
            : PaymentMethodModel.fromJson(json['payment_method'] as Map<String, dynamic>),
        paymentDeadline: json['payment_deadline'] == null
            ? null
            : DateTime.parse(json['payment_deadline'] as String),
        paymentCode: json['payment_code'] as String?,
        paidAt: json['paid_at'] == null ? null : DateTime.parse(json['paid_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'booking_code': bookingCode,
        'user_id': userId,
        'concert': concert.toJson(),
        'items': items.map((e) => e.toJson()).toList(),
        'subtotal': subtotal,
        'service_fee': serviceFee,
        'tax': tax,
        'discount': discount,
        'total': total,
        'status': status.value,
        'created_at': createdAt.toIso8601String(),
        'payment_method': paymentMethod?.toJson(),
        'payment_deadline': paymentDeadline?.toIso8601String(),
        'payment_code': paymentCode,
        'paid_at': paidAt?.toIso8601String(),
      };

  BookingModel copyWith({
    BookingStatus? status,
    PaymentMethodModel? paymentMethod,
    DateTime? paymentDeadline,
    String? paymentCode,
    DateTime? paidAt,
    int? discount,
    int? total,
  }) =>
      BookingModel(
        id: id,
        bookingCode: bookingCode,
        userId: userId,
        concert: concert,
        items: items,
        subtotal: subtotal,
        serviceFee: serviceFee,
        tax: tax,
        discount: discount ?? this.discount,
        total: total ?? this.total,
        status: status ?? this.status,
        createdAt: createdAt,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        paymentDeadline: paymentDeadline ?? this.paymentDeadline,
        paymentCode: paymentCode ?? this.paymentCode,
        paidAt: paidAt ?? this.paidAt,
      );
}
