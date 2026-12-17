import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vistara/app/app.dart';

void main() {
  testWidgets('Menampilkan Landing Page Vistara bergaya Mindtrip', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: VistaraApp()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Jelajah Nusantara,\natur kunjunganmu.'), findsOneWidget);
    expect(find.text('Mulai Jelajah'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
