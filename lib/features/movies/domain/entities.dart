class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}

class Cinema {
  const Cinema({
    required this.id,
    required this.name,
    required this.city,
    required this.location,
  });

  final String id;
  final String name;
  final String city;
  final GeoPoint location;
}

class Movie {
  const Movie({
    required this.id,
    required this.title,
    required this.posterUrl,
    required this.cinemaIds,
  });

  final int id;
  final String title;
  final String? posterUrl;

  /// Cines donde se exhibe.
  final Set<String> cinemaIds;
}

class MovieDetail {
  const MovieDetail({
    required this.id,
    required this.title,
    required this.englishTitle,
    required this.overview,
    required this.posterUrl,
    required this.backdropUrl,
    required this.trailerYoutubeKey,
    required this.runtimeMinutes,
  });

  final int id;
  final String title;
  final String englishTitle;
  final String overview;
  final String? posterUrl;
  final String? backdropUrl;
  final String? trailerYoutubeKey;
  final int? runtimeMinutes;
}

class Showtime {
  const Showtime({
    required this.id,
    required this.movieId,
    required this.cinemaId,
    required this.startsAt,
    required this.format,
  });

  final String id;
  final int movieId;
  final String cinemaId;
  final DateTime startsAt;

  /// 2D, 3D o IMAX; afecta el precio.
  final String format;
}
