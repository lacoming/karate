import 'package:go_router/go_router.dart';

import '../features/athletes/athlete_create_page.dart';
import '../features/athletes/athlete_details_page.dart';
import '../features/athletes/athletes_list_page.dart';
import '../features/home/home_page.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/athletes',
      builder: (context, state) => const AthletesListPage(),
    ),
    GoRoute(
      path: '/athletes/new',
      builder: (context, state) => const AthleteCreatePage(),
    ),
    GoRoute(
      path: '/athletes/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return AthleteDetailsPage(athleteId: id);
      },
    ),
  ],
);
