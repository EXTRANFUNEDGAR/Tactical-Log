import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../domain/entry_model.dart';

class LocationException implements Exception {
  LocationException(this.message);
  final String message;
  @override
  String toString() => message;
}

class LocationService {
  /// Pide permiso si hace falta y devuelve la posición actual.
  Future<GeoPoint> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw LocationException('Activa el GPS del teléfono.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw LocationException('Permiso de ubicación denegado.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw LocationException(
          'Permiso de ubicación bloqueado: actívalo en los Ajustes del teléfono.');
    }

    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return GeoPoint(
        latitude: pos.latitude,
        longitude: pos.longitude,
        altitude: pos.altitude,
        accuracy: pos.accuracy,
      );
    } on TimeoutException {
      throw LocationException(
          'No se obtuvo señal GPS a tiempo. Prueba al aire libre.');
    }
  }
}