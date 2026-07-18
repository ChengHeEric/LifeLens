class AppConstants {
  AppConstants._();

  static const String appName = 'LifeLens';
  static const String appVersion = '1.0.0';
  static const int eventClusteringGapHours = 4;
  static const int maxPhotosPerBatch = 500;
  static const int heatmapMinCount = 0;
  static const double minLatitude = -90.0;
  static const double maxLatitude = 90.0;
  static const double minLongitude = -180.0;
  static const double maxLongitude = 180.0;
  static const String dateFormatYear = 'yyyy';
  static const String dateFormatMonth = 'MMM yyyy';
  static const String dateFormatDay = 'MMM d, yyyy';
  static const String dateFormatFull = 'yyyy-MM-dd HH:mm:ss';
  static const Duration cacheExpiry = Duration(hours: 24);
  static const List<String> supportedExtensions = ['jpg', 'jpeg', 'png', 'heic', 'heif', 'raw', 'dng'];
}
