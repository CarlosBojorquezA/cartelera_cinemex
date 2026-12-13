import 'package:cartelera_cinemex/core/network/api_client.dart';
import 'package:cartelera_cinemex/features/movies/data/geolocator_location_service.dart';
import 'package:cartelera_cinemex/features/movies/data/movie_repository_impl.dart';
import 'package:cartelera_cinemex/features/movies/domain/entities.dart';
import 'package:cartelera_cinemex/features/movies/domain/movie_repository.dart';
import 'package:cartelera_cinemex/features/movies/domain/proximity.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final movieRepositoryProvider = Provider<MovieRepository>(
  (ref) => MovieRepositoryImpl(ref.watch(apiClientProvider)),
);

final locationServiceProvider = Provider<LocationService>(
  (ref) => GeolocatorLocationService(),
);

/// Ciudad elegida a mano cuando el usuario no concede la ubicación.
class ManualLocation extends Notifier<GeoPoint?> {
  @override
  GeoPoint? build() => null;

  void set(GeoPoint? point) => state = point;
}

final manualLocationProvider = NotifierProvider<ManualLocation, GeoPoint?>(
  ManualLocation.new,
);

final userLocationProvider = FutureProvider<GeoPoint>((ref) async {
  final manual = ref.watch(manualLocationProvider);
  if (manual != null) return manual;
  return ref.watch(locationServiceProvider).currentLocation();
});

final nearbyCatalogProvider = FutureProvider<NearbyCatalog>((ref) async {
  final repo = ref.watch(movieRepositoryProvider);
  final location = await ref.watch(userLocationProvider.future);
  final cinemas = await repo.getCinemas();
  final movies = await repo.getNowPlaying();
  return buildNearbyCatalog(location, cinemas, movies);
});

final movieDetailProvider = FutureProvider.family<MovieDetail, int>(
  (ref, id) => ref.watch(movieRepositoryProvider).getMovieDetail(id),
);

/// Funciones de la película solo en los cines cercanos.
final showtimesProvider = FutureProvider.family<List<Showtime>, int>((
  ref,
  movieId,
) async {
  final catalog = await ref.watch(nearbyCatalogProvider.future);
  return ref.watch(movieRepositoryProvider).getShowtimes(movieId, [
    for (final c in catalog.cinemas) c.cinema.id,
  ]);
});
