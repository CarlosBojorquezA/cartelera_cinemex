import 'package:cartelera_cinemex/features/booking/presentation/booking_page.dart';
import 'package:cartelera_cinemex/features/home/presentation/pages/home_page.dart';
import 'package:cartelera_cinemex/features/movies/presentation/pages/movie_detail_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum AppRoute {
  home('/'),
  movie('/movie/:id'),
  booking('/booking');

  const AppRoute(this.path);

  final String path;
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoute.home.path,
    routes: [
      GoRoute(
        path: AppRoute.home.path,
        name: AppRoute.home.name,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: AppRoute.movie.path,
        name: AppRoute.movie.name,
        redirect: (context, state) =>
            int.tryParse(state.pathParameters['id'] ?? '') == null
            ? AppRoute.home.path
            : null,
        builder: (context, state) =>
            MovieDetailPage(movieId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: AppRoute.booking.path,
        name: AppRoute.booking.name,
        // La compra requiere la función elegida; sin ella vuelve al inicio.
        redirect: (context, state) =>
            state.extra is BookingArgs ? null : AppRoute.home.path,
        builder: (context, state) =>
            BookingPage(args: state.extra! as BookingArgs),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
