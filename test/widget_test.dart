import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vistara/app/app.dart';

void main() {
  testWidgets('Menampilkan halaman utama Vistara bergaya Mindtrip', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: VistaraApp()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Jelajah Nusantara,\ndengan caramu.'), findsOneWidget);
    expect(find.text('Inspirasi Perjalanan'), findsOneWidget);
    expect(find.text('Pulau Padar'), findsWidgets);
  });
}
