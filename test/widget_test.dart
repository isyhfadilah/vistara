import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vistara/app/app.dart';
import 'package:vistara/app/theme/app_theme.dart';
import 'package:vistara/features/auth/presentation/pages/login_page.dart';
import 'package:vistara/features/destinations/presentation/pages/destination_detail_page.dart';
import 'package:vistara/features/destinations/presentation/pages/destination_list_page.dart';
import 'package:vistara/features/reservations/presentation/pages/reservation_form_page.dart';
import 'package:vistara/features/reservations/presentation/pages/reservation_list_page.dart';

void main() {
  testWidgets('Landing Page Vistara sinematik tampil rapi di desktop', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: VistaraApp()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('Nusantara'), findsWidgets);
    expect(find.text('SOROTAN MINGGU INI'), findsOneWidget);
    expect(find.text('KURASI NUSANTARA'), findsOneWidget);
    expect(find.text('Buat Reservasi Sekarang'), findsOneWidget);
    expect(find.text('Mulai Jelajah'), findsOneWidget);
  });

  testWidgets('Landing Page Vistara sinematik tampil rapi di mobile tanpa overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: VistaraApp()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('Nusantara'), findsWidgets);
    expect(find.text('Buat Reservasi Sekarang'), findsOneWidget);
    expect(find.text('Mulai Jelajah'), findsOneWidget);
  });

  testWidgets('Seluruh halaman utama (Login, Katalog, Detail, Form, Reservasi) tampil tanpa overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final pages = <Widget>[
      const LoginPage(),
      const DestinationListPage(),
      const DestinationDetailPage(destinationId: 'dest-6'),
      const ReservationFormPage(destinationId: 'dest-6'),
      const ReservationListPage(),
    ];

    for (final page in pages) {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(theme: AppTheme.light, home: page),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
    }
  });
}
