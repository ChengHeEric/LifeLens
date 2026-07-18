import 'dart:math' as math;
import 'package:uuid/uuid.dart';
import '../models/photo_model.dart';
import '../models/photo_event_model.dart';

class ClusteringService {
  static const _defaultGapHours = 4;
  static const _defaultLocationRadiusKm = 1.0;
  static const _uuid = Uuid();

  final int gapHours;
  final double locationRadiusKm;

  const ClusteringService({
    this.gapHours = _defaultGapHours,
    this.locationRadiusKm = _defaultLocationRadiusKm,
  });

  List<PhotoEvent> clusterByTime(List<PhotoModel> photos) {
    if (photos.isEmpty) return [];
    if (photos.length == 1) {
      return [_createEvent(photos.first)];
    }

    final sorted = List<PhotoModel>.from(photos)
      ..sort((a, b) => a.dateTaken.compareTo(b.dateTaken));

    final events = <List<PhotoModel>>[];
    var currentCluster = <PhotoModel>[sorted.first];

    for (int i = 1; i < sorted.length; i++) {
      final gap = sorted[i].dateTaken.difference(sorted[i - 1].dateTaken);
      if (gap.inHours >= gapHours) {
        events.add(List.from(currentCluster));
        currentCluster = <PhotoModel>[sorted[i]];
      } else {
        currentCluster.add(sorted[i]);
      }
    }
    if (currentCluster.isNotEmpty) {
      events.add(currentCluster);
    }

    return events.map((cluster) => _buildEvent(cluster)).toList()
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
  }

  List<PhotoEvent> clusterByTimeAndLocation(List<PhotoModel> photos) {
    final timeClusters = clusterByTime(photos);

    final refinedEvents = <PhotoEvent>[];
    for (final event in timeClusters) {
      final locationClusters = _clusterByLocation(event.photos);
      for (final locCluster in locationClusters) {
        refinedEvents.add(_buildEvent(locCluster));
      }
    }

    return refinedEvents..sort((a, b) => b.startDate.compareTo(a.startDate));
  }

  PhotoEvent createSingleEvent(List<PhotoModel> photos) {
    if (photos.isEmpty) {
      throw ArgumentError('photos must not be empty');
    }
    final sorted = List<PhotoModel>.from(photos)
      ..sort((a, b) => a.dateTaken.compareTo(b.dateTaken));

    return _buildEvent(sorted);
  }

  List<List<PhotoModel>> _clusterByLocation(List<PhotoModel> photos) {
    if (photos.length < 2) return [photos];

    final clusters = <List<PhotoModel>>[];
    final visited = <int>{};

    for (int i = 0; i < photos.length; i++) {
      if (visited.contains(i)) continue;

      final cluster = <PhotoModel>[photos[i]];
      visited.add(i);

      for (int j = i + 1; j < photos.length; j++) {
        if (visited.contains(j)) continue;
        if (_isNearby(photos[i], photos[j])) {
          cluster.add(photos[j]);
          visited.add(j);
        }
      }
      clusters.add(cluster);
    }

    return clusters;
  }

  bool _isNearby(PhotoModel a, PhotoModel b) {
    if (a.latitude == null || a.longitude == null || b.latitude == null || b.longitude == null) {
      return false;
    }
    final distance = _haversineDistance(
      a.latitude!, a.longitude!,
      b.latitude!, b.longitude!,
    );
    return distance <= locationRadiusKm;
  }

  double _haversineDistance(double lat1, double lon1, double lat2, double lon2) {
    const R = 6371.0;
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a = _sinSquared(dLat / 2) +
        math.cos(_toRadians(lat1)) * math.cos(_toRadians(lat2)) * _sinSquared(dLon / 2);
    return R * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  double _toRadians(double degrees) => degrees * 3.141592653589793 / 180;
  double _sinSquared(double x) => math.sin(x) * math.sin(x);

  PhotoEvent _buildEvent(List<PhotoModel> cluster) {
    final sorted = List<PhotoModel>.from(cluster)
      ..sort((a, b) => a.dateTaken.compareTo(b.dateTaken));

    final avgLat = _average(cluster.where((p) => p.latitude != null).map((p) => p.latitude!));
    final avgLng = _average(cluster.where((p) => p.longitude != null).map((p) => p.longitude!));

    return PhotoEvent(
      id: _uuid.v4(),
      title: _generateTitle(sorted.first.dateTaken, cluster.length),
      startDate: sorted.first.dateTaken,
      endDate: sorted.last.dateTaken,
      photos: sorted,
      centerLatitude: avgLat,
      centerLongitude: avgLng,
    );
  }

  String _generateTitle(DateTime date, int photoCount) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final month = months[date.month - 1];
    final day = date.day;
    final year = date.year;
    final suffix = photoCount > 1 ? ' · $photoCount photos' : '';

    return '$month $day, $year$suffix';
  }

  double _average(Iterable<double> values) {
    final list = values.toList();
    if (list.isEmpty) return 0;
    return list.reduce((a, b) => a + b) / list.length;
  }

  PhotoEvent _createEvent(PhotoModel photo) {
    return PhotoEvent(
      id: _uuid.v4(),
      title: _generateTitle(photo.dateTaken, 1),
      startDate: photo.dateTaken,
      endDate: photo.dateTaken,
      photos: [photo],
      centerLatitude: photo.latitude,
      centerLongitude: photo.longitude,
    );
  }
}
