import '../domain/entry_model.dart';

String formatCoords(double lat, double lon) =>
    '${lat.toStringAsFixed(5)}, ${lon.toStringAsFixed(5)}';

String formatGeoMeta(GeoPoint g) {
  final parts = <String>[
    if (g.accuracy != null) '±${g.accuracy!.round()} m',
    if (g.altitude != null) 'alt ${g.altitude!.round()} m',
  ];
  return parts.join(' · ');
}