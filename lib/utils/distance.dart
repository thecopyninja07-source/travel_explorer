import 'dart:math' as math;

/// Distance in kilometres between two points on Earth.
///
/// This is the "haversine" formula. It uses the average Earth radius
/// (6371 km) and the latitude/longitude of both points.
double distanceInKm(double lat1, double lon1, double lat2, double lon2) {
  const earthRadiusKm = 6371.0;
  final dLat = _toRadians(lat2 - lat1);
  final dLon = _toRadians(lon2 - lon1);
  final a = math.pow(math.sin(dLat / 2), 2) +
      math.cos(_toRadians(lat1)) *
          math.cos(_toRadians(lat2)) *
          math.pow(math.sin(dLon / 2), 2);
  final c = 2 * math.asin(math.min(1, math.sqrt(a)));
  return earthRadiusKm * c;
}

double _toRadians(double degrees) => degrees * math.pi / 180;
