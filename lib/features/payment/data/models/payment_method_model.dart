import 'package:flutter/material.dart';

enum PaymentType {
  va('va', 'Virtual Account', Icons.account_balance_rounded),
  ewallet('ewallet', 'E-Wallet', Icons.account_balance_wallet_rounded),
  qris('qris', 'QRIS', Icons.qr_code_2_rounded),
  card('card', 'Kartu Kredit / Debit', Icons.credit_card_rounded);

  const PaymentType(this.value, this.label, this.icon);

  final String value;
  final String label;
  final IconData icon;

  static PaymentType fromValue(String? v) =>
      PaymentType.values.firstWhere((e) => e.value == v, orElse: () => PaymentType.va);
}

class PaymentMethodModel {
  const PaymentMethodModel({
    required this.code,
    required this.name,
    required this.type,
    required this.fee,
    this.iconUrl,
    this.brandColor,
  });

  final String code;
  final String name;
  final PaymentType type;
  final int fee;
  final String? iconUrl;

  /// Warna brand (hex tanpa #) untuk logo placeholder.
  final String? brandColor;

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) => PaymentMethodModel(
        code: json['code'] as String,
        name: json['name'] as String,
        type: PaymentType.fromValue(json['type'] as String?),
        fee: (json['fee'] as num? ?? 0).toInt(),
        iconUrl: json['icon_url'] as String?,
        brandColor: json['brand_color'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'code': code,
        'name': name,
        'type': type.value,
        'fee': fee,
        'icon_url': iconUrl,
        'brand_color': brandColor,
      };
}
