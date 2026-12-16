import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vistara/app/app.dart';

void main() {
  testWidgets('Menampilkan halaman utama Vistara Immersive Magazine & Bento', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: VistaraApp()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Pulau Padar'), findsWidgets);
    expect(find.text('Jelajah'), findsOneWidget);
    expect(find.text('Reservasi'), findsOneWidget);
  });
}
