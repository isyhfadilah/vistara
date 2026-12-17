import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/destinations/presentation/pages/destination_detail_page.dart';
import '../../features/destinations/presentation/pages/destination_list_page.dart';
import '../../features/landing/presentation/pages/landing_page.dart';
import '../../features/reservations/presentation/pages/reservation_form_page.dart';
import '../../features/reservations/presentation/pages/reservation_list_page.dart';
import '../widgets/user_shell.dart';

bool _requiresAuth(String location) {
  return location == '/reservations' ||
      location.startsWith('/reservations/') ||
      RegExp(r'^/destinations/[^/]+/reserve/?$').hasMatch(location);
}

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.onDispose(refreshNotifier.dispose);

  ref.listen<AuthState>(authProvider, (_, _) {
    refreshNotifier.refresh();
  });

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final isLoggedIn = ref.read(authProvider).isLoggedIn;
      final path = state.uri.path;

      if (!isLoggedIn && _requiresAuth(path)) {
        final from = Uri.encodeComponent(state.uri.toString());
        return '/login?from=$from';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        name: 'landing',
        builder: (context, state) => const LandingPage(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) {
          final from = state.uri.queryParameters['from'];
          return LoginPage(redirectTo: from);
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return UserShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/destinations',
                name: 'destinations',
                builder: (context, state) => const DestinationListPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/reservations',
                name: 'reservations',
                builder: (context, state) => const ReservationListPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/destinations/:id',
        name: 'destination-detail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return DestinationDetailPage(destinationId: id);
        },
      ),
      GoRoute(
        path: '/destinations/:id/reserve',
        name: 'reservation-create',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ReservationFormPage(destinationId: id);
        },
      ),
    ],
  );
});
