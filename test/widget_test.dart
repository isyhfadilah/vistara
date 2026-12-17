import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vistara/app/app.dart';
import 'package:vistara/app/theme/app_theme.dart';
import 'package:vistara/core/network/dio_client.dart';
import 'package:vistara/core/storage/token_storage.dart';
import 'package:vistara/features/auth/data/auth_repository.dart';
import 'package:vistara/features/destinations/data/destinations_repository.dart';
import 'package:vistara/features/destinations/domain/destination.dart';
import 'package:vistara/features/destinations/presentation/pages/destination_list_page.dart';
import 'package:vistara/features/reservations/data/reservations_repository.dart';
import 'package:vistara/features/reservations/domain/reservation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository()
    : super(
        client: DioClient(
          tokenStorage: const TokenStorage(FlutterSecureStorage()),
        ),
        tokenStorage: const TokenStorage(FlutterSecureStorage()),
      );

  @override
  Future<String?> readSavedToken() async => null;

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    return AuthUser(
      id: 'user-4',
      name: 'User Kelompok 4',
      email: email.trim(),
      role: 'USER',
      groupId: 4,
    );
  }

  @override
  Future<void> logout() async {}
}

class _FakeDestinationsRepository extends DestinationsRepository {
  _FakeDestinationsRepository()
    : super(
        DioClient(tokenStorage: const TokenStorage(FlutterSecureStorage())),
      );

  @override
  Future<List<Destination>> fetchDestinations({
    int page = 1,
    int limit = 50,
    String? search,
  }) async {
    return const [
      Destination(
        id: 'dest-6',
        name: 'Pulau Padar',
        location: 'Labuan Bajo, NTT',
        price: 150000,
        category: 'Pantai',
        isFeatured: true,
        description: 'Pemandangan tiga teluk berpasir beda warna.',
      ),
    ];
  }
}

class _FakeReservationsRepository extends ReservationsRepository {
  _FakeReservationsRepository()
    : super(
        DioClient(tokenStorage: const TokenStorage(FlutterSecureStorage())),
      );

  @override
  Future<List<Reservation>> fetchReservations({
    int page = 1,
    int limit = 50,
  }) async => const [];
}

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

  testWidgets('Halaman Jelajah bergaya Traveloka tampil rapi di mobile tanpa overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          home: const DestinationListPage(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Jelajah Destinasi Nusantara'), findsOneWidget);
    expect(find.text('Destinasi Populer'), findsOneWidget);
  });

  testWidgets('Pengguna belum login diarahkan ke Login saat mencoba reservasi', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
          destinationsRepositoryProvider.overrideWithValue(
            _FakeDestinationsRepository(),
          ),
          reservationsRepositoryProvider.overrideWithValue(
            _FakeReservationsRepository(),
          ),
        ],
        child: const VistaraApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    final reserveBtn = find.text('Buat Reservasi Sekarang');
    await tester.ensureVisible(reserveBtn);
    await tester.tap(reserveBtn);
    await tester.pumpAndSettle();

    // Tertahan di halaman Login dengan pesan pemberitahuan
    expect(
      find.text(
        'Silakan masuk terlebih dahulu untuk membuat atau melihat reservasi.',
      ),
      findsOneWidget,
    );
    expect(find.text('Konfirmasi Reservasi'), findsNothing);

    // Isi email & password lalu klik Masuk, langsung diarahkan ke form reservasi tujuan
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'user4@community.test',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi Reservasi'), findsOneWidget);
  });
}
