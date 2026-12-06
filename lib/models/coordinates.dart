import 'dart:math' as math;

class Coordinates {
  Coordinates(this.latitude, this.longitude) {
    if (!isValid(latitude, longitude)) {
      throw ArgumentError('Koordinat di luar rentang lintang/bujur.');
    }
  }

  final double latitude, longitude;

  static bool isValid(double? latitude, double? longitude) =>
      latitude != null &&
      longitude != null &&
      latitude.isFinite &&
      longitude.isFinite &&
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180;

  double distanceTo(Coordinates other) {
    const radians = math.pi / 180;
    final latitudeDelta = (other.latitude - latitude) * radians;
    final longitudeDelta = (other.longitude - longitude) * radians;
    final haversine =
        math.pow(math.sin(latitudeDelta / 2), 2) +
        math.cos(latitude * radians) *
            math.cos(other.latitude * radians) *
            math.pow(math.sin(longitudeDelta / 2), 2);
    return 2 * 6371000 * math.asin(math.sqrt(haversine.clamp(0, 1)));
  }
}

String distanceLabel(double metres) => metres < 1000
    ? '${metres.round()} m'
    : '${(metres / 1000).toStringAsFixed(1)} km';
