import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vistara/app/app.dart';

void main() {
  testWidgets('Menampilkan halaman utama Vistara tanpa login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: VistaraApp()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Mau jelajah ke mana\nminggu ini?'), findsOneWidget);
    expect(find.text('Pilihan Populer'), findsOneWidget);
    expect(find.text('Pulau Padar'), findsWidgets);
    expect(find.text('Reservasi'), findsOneWidget);
  });
}
