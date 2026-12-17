import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/destinations/presentation/pages/destination_detail_page.dart';
import '../../features/destinations/presentation/pages/destination_list_page.dart';
import '../../features/landing/presentation/pages/landing_page.dart';
import '../../features/reservations/presentation/pages/reservation_form_page.dart';
import '../../features/reservations/presentation/pages/reservation_list_page.dart';
import '../widgets/user_shell.dart';

final appRouter = GoRouter(
  // Mulai dari Landing Page bergaya Mindtrip.ai sebelum masuk ke katalog/login.
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'landing',
      builder: (context, state) => const LandingPage(),
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginPage(),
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
