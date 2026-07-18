import 'package:hive/hive.dart';
import '../models/photo_model.dart';
import '../models/photo_event_model.dart';
import '../models/analytics_model.dart';
import '../services/photo_service.dart';
import '../services/analytics_service.dart';
import '../services/clustering_service.dart';

class PhotoRepository {
  final PhotoService _photoService;
  final AnalyticsService _analyticsService;
  final ClusteringService _clusteringService;
  final Box<String> _cacheBox;

  List<PhotoModel> _photos = [];
  List<PhotoEvent> _events = [];
  PhotoAnalytics? _analytics;

  PhotoRepository({
    required PhotoService photoService,
    required AnalyticsService analyticsService,
    required ClusteringService clusteringService,
    required Box<String> cacheBox,
  })  : _photoService = photoService,
        _analyticsService = analyticsService,
        _clusteringService = clusteringService,
        _cacheBox = cacheBox;

  List<PhotoModel> get photos => List.unmodifiable(_photos);
  List<PhotoEvent> get events => List.unmodifiable(_events);
  PhotoAnalytics? get analytics => _analytics;

  Future<List<PhotoModel>> scanPhotos() async {
    _photos = await _photoService.scanPhotos();
    _analytics = _analyticsService.computeAnalytics(_photos);
    _events = _clusteringService.clusterByTimeAndLocation(_photos);
    _cachePhotos();
    return _photos;
  }

  List<PhotoModel> getPhotosInRange(DateTime start, DateTime end) {
    return _photos.where((p) =>
        p.dateTaken.isAfter(start.subtract(const Duration(seconds: 1))) &&
        p.dateTaken.isBefore(end.add(const Duration(seconds: 1)))).toList()
      ..sort((a, b) => b.dateTaken.compareTo(a.dateTaken));
  }

  List<PhotoModel> getPhotosOnDay(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(hours: 24));
    return getPhotosInRange(start, end);
  }

  List<PhotoModel> getPhotosInMonth(int year, int month) {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 1);
    return getPhotosInRange(start, end);
  }

  List<PhotoModel> getPhotosInYear(int year) {
    final start = DateTime(year, 1, 1);
    final end = DateTime(year + 1, 1, 1);
    return getPhotosInRange(start, end);
  }

  List<PhotoEvent> getEventsInRange(DateTime start, DateTime end) {
    return _events.where((e) =>
        e.startDate.isBefore(end) && e.endDate.isAfter(start)).toList();
  }

  List<PhotoEvent> getEventsInYear(int year) {
    final start = DateTime(year, 1, 1);
    final end = DateTime(year + 1, 1, 1);
    return getEventsInRange(start, end);
  }

  HeatmapData getHeatmapForYear(int year) {
    return _analyticsService.generateHeatmap(_photos, year);
  }

  PhotoAnalytics computeAnalytics() {
    _analytics = _analyticsService.computeAnalytics(_photos);
    return _analytics!;
  }

  List<PhotoEvent> recluster({int? gapHours, double? locationRadiusKm}) {
    final service = ClusteringService(
      gapHours: gapHours ?? 4,
      locationRadiusKm: locationRadiusKm ?? 1.0,
    );
    _events = service.clusterByTimeAndLocation(_photos);
    return List.unmodifiable(_events);
  }

  Map<int, int> getYearlyCounts() {
    final counts = <int, int>{};
    for (final photo in _photos) {
      counts[photo.dateTaken.year] = (counts[photo.dateTaken.year] ?? 0) + 1;
    }
    return counts;
  }

  List<int> getAvailableYears() {
    final years = _photos.map((p) => p.dateTaken.year).toSet().toList();
    years.sort();
    return years;
  }

  void _cachePhotos() {
    try {
      final json = _photos.map((p) => p.toJson()).toList();
      _cacheBox.put('photos', json.toString());
    } catch (_) {}
  }

  void clearCache() {
    _photos = [];
    _events = [];
    _analytics = null;
    _cacheBox.clear();
  }
}
