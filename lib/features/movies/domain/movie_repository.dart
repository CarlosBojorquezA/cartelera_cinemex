import 'package:cartelera_cinemex/features/movies/domain/entities.dart';

abstract interface class MovieRepository {
  Future<List<Cinema>> getCinemas();
  Future<List<Movie>> getNowPlaying();
  Future<MovieDetail> getMovieDetail(int id);
  Future<List<Showtime>> getShowtimes(int movieId, List<String> cinemaIds);
}

abstract interface class LocationService {
  /// Lanza [LocationFailure] si no hay permiso o el GPS está apagado.
  Future<GeoPoint> currentLocation();
}
