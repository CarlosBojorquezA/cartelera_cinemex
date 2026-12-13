import 'package:cartelera_cinemex/core/errors/app_failure.dart';
import 'package:cartelera_cinemex/core/network/api_client.dart';
import 'package:cartelera_cinemex/features/movies/domain/entities.dart';
import 'package:cartelera_cinemex/features/movies/domain/movie_repository.dart';

class MovieRepositoryImpl implements MovieRepository {
  MovieRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<Cinema>> getCinemas() async =>
      _list(await _api.get('/cinemas'), _cinema);

  @override
  Future<List<Movie>> getNowPlaying() async =>
      _list(await _api.get('/movies'), _movie);

  @override
  Future<MovieDetail> getMovieDetail(int id) async =>
      _parse(await _api.get('/movies/$id'), _detail);

  @override
  Future<List<Showtime>> getShowtimes(
    int movieId,
    List<String> cinemaIds,
  ) async => _list(
    await _api.get('/movies/$movieId/showtimes', {
      'cinemaIds': cinemaIds.join(','),
    }),
    _showtime,
  );

  static Cinema _cinema(Map<String, dynamic> j) => Cinema(
    id: j['id'] as String,
    name: j['name'] as String,
    city: j['city'] as String,
    location: GeoPoint(
      (j['lat'] as num).toDouble(),
      (j['lng'] as num).toDouble(),
    ),
  );

  static Movie _movie(Map<String, dynamic> j) => Movie(
    id: j['id'] as int,
    title: j['title'] as String,
    posterUrl: j['posterUrl'] as String?,
    cinemaIds: (j['cinemaIds'] as List).cast<String>().toSet(),
  );

  static MovieDetail _detail(Map<String, dynamic> j) => MovieDetail(
    id: j['id'] as int,
    title: j['title'] as String,
    englishTitle: (j['englishTitle'] as String?) ?? j['title'] as String,
    overview: (j['overview'] as String?) ?? '',
    posterUrl: j['posterUrl'] as String?,
    backdropUrl: j['backdropUrl'] as String?,
    trailerYoutubeKey: j['trailerYoutubeKey'] as String?,
    runtimeMinutes: j['runtimeMinutes'] as int?,
  );

  static Showtime _showtime(Map<String, dynamic> j) => Showtime(
    id: j['id'] as String,
    movieId: j['movieId'] as int,
    cinemaId: j['cinemaId'] as String,
    // Hora local del cine, sin zona: DateTime.parse la deja como local.
    startsAt: DateTime.parse(j['startsAt'] as String),
    format: j['format'] as String,
  );
}

/// Convierte JSON en entidades; un formato inesperado es [DataFailure].
T _parse<T>(Object? json, T Function(Map<String, dynamic>) fromJson) {
  try {
    return fromJson(json! as Map<String, dynamic>);
  } on TypeError catch (e) {
    throw DataFailure(cause: e);
  }
}

List<T> _list<T>(Object? json, T Function(Map<String, dynamic>) fromJson) {
  if (json is! List) throw DataFailure(cause: json);
  return [for (final item in json) _parse(item, fromJson)];
}
