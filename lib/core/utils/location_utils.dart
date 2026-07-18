String locationLabel(double lat, double lng) {
  final latStr = '${lat.toStringAsFixed(1)}°${lat >= 0 ? "N" : "S"}';
  final lngStr = '${lng.toStringAsFixed(1)}°${lng >= 0 ? "E" : "W"}';
  return '$latStr, $lngStr';
}
