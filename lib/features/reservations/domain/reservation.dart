import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';

enum ReservationStatus {
  pending,
  confirmed,
  completed,
  cancelled;

  static ReservationStatus fromApi(String? raw) {
    return switch (raw?.trim().toUpperCase()) {
      'CONFIRMED' => ReservationStatus.confirmed,
      'COMPLETED' => ReservationStatus.completed,
      'CANCELLED' || 'CANCELED' => ReservationStatus.cancelled,
      _ => ReservationStatus.pending,
    };
  }

  String get label => switch (this) {
    ReservationStatus.pending => 'Menunggu',
    ReservationStatus.confirmed => 'Dikonfirmasi',
    ReservationStatus.completed => 'Selesai',
    ReservationStatus.cancelled => 'Dibatalkan',
  };

  Color get backgroundColor => switch (this) {
    ReservationStatus.pending => AppColors.warningSoft,
    ReservationStatus.confirmed => AppColors.successSoft,
    ReservationStatus.completed => AppColors.infoSoft,
    ReservationStatus.cancelled => AppColors.errorSoft,
  };

  Color get textColor => switch (this) {
    ReservationStatus.pending => AppColors.warningText,
    ReservationStatus.confirmed => AppColors.successText,
    ReservationStatus.completed => AppColors.infoText,
    ReservationStatus.cancelled => AppColors.errorText,
  };
}

class Reservation {
  const Reservation({
    required this.id,
    required this.destinationId,
    required this.destinationName,
    required this.destinationLocation,
    required this.pricePerPerson,
    required this.visitDate,
    required this.people,
    required this.status,
    required this.createdAt,
    this.destinationImageUrl,
    this.serverTotalPrice,
  });

  final String id;
  final String destinationId;
  final String destinationName;
  final String destinationLocation;
  final int pricePerPerson;
  final DateTime visitDate;
  final int people;
  final ReservationStatus status;
  final DateTime createdAt;
  final String? destinationImageUrl;
  final int? serverTotalPrice;

  int get totalPrice => serverTotalPrice ?? (pricePerPerson * people);

  factory Reservation.fromJson(Map<String, dynamic> json) {
    final destMap = json['destination'] is Map<String, dynamic>
        ? json['destination'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final people = _asInt(json['people'], fallback: 1);
    final pricePerPerson = _asInt(
      destMap['price'] ?? json['pricePerPerson'] ?? json['price'],
    );
    final rawTotal = json['totalPrice'] ?? json['total_price'];
    final serverTotal = rawTotal != null ? _asInt(rawTotal) : null;

    final rawImage =
        (destMap['imageUrl'] ??
                destMap['image_url'] ??
                destMap['image'] ??
                json['destinationImageUrl'])
            ?.toString();

    return Reservation(
      id: json['id']?.toString() ?? '',
      destinationId:
          (json['destinationId'] ?? json['destination_id'] ?? destMap['id'])
              ?.toString() ??
          '',
      destinationName:
          (destMap['name'] ?? json['destinationName'] ?? 'Destinasi Wisata')
              .toString(),
      destinationLocation:
          (destMap['location'] ?? json['destinationLocation'] ?? '-').toString(),
      pricePerPerson: pricePerPerson,
      visitDate: _parseDate(json['visitDate'] ?? json['visit_date']),
      people: people,
      status: ReservationStatus.fromApi(json['status']?.toString()),
      createdAt: _parseDate(json['createdAt'] ?? json['created_at']),
      destinationImageUrl:
          rawImage != null && rawImage.trim().isNotEmpty ? rawImage.trim() : null,
      serverTotalPrice: serverTotal,
    );
  }
}

int _asInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

DateTime _parseDate(dynamic value) {
  if (value is String && value.isNotEmpty) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed.toLocal();
  }
  return DateTime.now();
}
