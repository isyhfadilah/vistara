import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vistara/app/app.dart';

void main() {
  testWidgets('Landing Page Vistara tampil rapi dan interaktif di desktop', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: VistaraApp()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Jelajah Nusantara,\natur kunjunganmu.'), findsOneWidget);
    expect(find.text('Mau suasana seperti apa?'), findsOneWidget);
    expect(find.text('SIMULASI CEPAT'), findsOneWidget);
    expect(find.text('Mulai Jelajah'), findsOneWidget);
    expect(find.text('Masuk'), findsWidgets);
  });

  testWidgets('Landing Page Vistara tampil rapi di layar mobile tanpa overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: VistaraApp()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Jelajah Nusantara,\natur kunjunganmu.'), findsOneWidget);
    expect(find.text('Mau suasana seperti apa?'), findsOneWidget);
    expect(find.text('Mulai Jelajah'), findsOneWidget);
    expect(find.text('Masuk'), findsWidgets);
  });
}
