import 'dart:math' as math;

import 'package:cartelera_cinemex/features/movies/domain/entities.dart';

/// Radio en el que un cine se considera "cercano".
const nearbyRadiusKm = 60.0;

/// Si no hay cines dentro del radio, se muestran los N más cercanos.
const fallbackCinemaCount = 2;

class NearbyCinema {
  const NearbyCinema(this.cinema, this.distanceKm);

  final Cinema cinema;
  final double distanceKm;
}

class NearbyCatalog {
  const NearbyCatalog({
    required this.cinemas,
    required this.movies,
    required this.outsideCoverage,
  });

  /// Ordenados del más cercano al más lejano.
  final List<NearbyCinema> cinemas;
  final List<Movie> movies;

  /// true cuando ningún cine estaba dentro de [nearbyRadiusKm].
  final bool outsideCoverage;

  Cinema? cinemaById(String id) {
    for (final c in cinemas) {
      if (c.cinema.id == id) return c.cinema;
    }
    return null;
  }
}

/// Distancia en km con la fórmula de Haversine.
double distanceKm(GeoPoint a, GeoPoint b) {
  const earthRadiusKm = 6371.0;
  double rad(double deg) => deg * math.pi / 180;
  final dLat = rad(b.latitude - a.latitude);
  final dLng = rad(b.longitude - a.longitude);
  final h =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(a.latitude)) *
          math.cos(rad(b.latitude)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * earthRadiusKm * math.asin(math.sqrt(h));
}

/// Cines cercanos al usuario y solo las películas que se exhiben en ellos.
NearbyCatalog buildNearbyCatalog(
  GeoPoint user,
  List<Cinema> cinemas,
  List<Movie> movies,
) {
  final sorted =
      cinemas.map((c) => NearbyCinema(c, distanceKm(user, c.location))).toList()
        ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
  final inRadius = sorted.where((c) => c.distanceKm <= nearbyRadiusKm).toList();
  final nearby = inRadius.isNotEmpty
      ? inRadius
      : sorted.take(fallbackCinemaCount).toList();
  final ids = nearby.map((c) => c.cinema.id).toSet();
  return NearbyCatalog(
    cinemas: nearby,
    movies: movies.where((m) => m.cinemaIds.any(ids.contains)).toList(),
    outsideCoverage: inRadius.isEmpty,
  );
}
