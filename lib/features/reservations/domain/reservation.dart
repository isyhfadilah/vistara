import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';

enum ReservationStatus {
  pending,
  confirmed,
  completed,
  cancelled;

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

  int get totalPrice => pricePerPerson * people;
}
