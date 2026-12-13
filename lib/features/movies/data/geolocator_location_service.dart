import 'dart:async';

import 'package:cartelera_cinemex/core/errors/app_failure.dart';
import 'package:cartelera_cinemex/features/movies/domain/entities.dart';
import 'package:cartelera_cinemex/features/movies/domain/movie_repository.dart';
import 'package:geolocator/geolocator.dart';

class GeolocatorLocationService implements LocationService {
  @override
  Future<GeoPoint> currentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailure(
        'Activa la ubicación del teléfono para ver los cines cercanos.',
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw LocationFailure(
        'Necesitamos tu ubicación para mostrar los cines cercanos.',
        cause: permission,
      );
    }
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return GeoPoint(position.latitude, position.longitude);
    } on TimeoutException catch (e) {
      throw LocationFailure('No se pudo obtener tu ubicación.', cause: e);
    } on LocationServiceDisabledException catch (e) {
      throw LocationFailure('Activa la ubicación del teléfono.', cause: e);
    }
  }
}
