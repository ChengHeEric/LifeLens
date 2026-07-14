import 'package:flutter_test/flutter_test.dart';
import 'package:lifelens/data/models/photo_model.dart';
import 'package:lifelens/data/services/analytics_service.dart';

void main() {
  group('AnalyticsService', () {
    late AnalyticsService service;

    setUp(() {
      service = AnalyticsService();
    });

    group('computeAnalytics', () {
      test('returns zero stats for empty photos', () {
        final result = service.computeAnalytics([]);
        expect(result.totalPhotos, 0);
        expect(result.totalScreenshots, 0);
        expect(result.averagePhotosPerDay, 0);
        expect(result.longestStreak, 0);
      });

      test('computes basic photo counts correctly', () {
        final photos = [
          _photo('1', DateTime(2024, 6, 1, 10, 0), isScreenshot: false),
          _photo('2', DateTime(2024, 6, 1, 14, 0), isScreenshot: true),
          _photo('3', DateTime(2024, 6, 2, 9, 0), isScreenshot: false),
        ];
        final result = service.computeAnalytics(photos);
        expect(result.totalPhotos, 3);
        expect(result.totalScreenshots, 1);
        expect(result.totalCameraPhotos, 2);
        expect(result.daysWithPhotos, 2);
      });

      test('computes location stats correctly', () {
        final photos = [
          _photo('1', DateTime(2024, 6, 1), lat: 37.7, lng: -122.4),
          _photo('2', DateTime(2024, 6, 2), lat: null, lng: null),
          _photo('3', DateTime(2024, 6, 3), lat: 40.7, lng: -74.0),
        ];
        final result = service.computeAnalytics(photos);
        expect(result.photosWithLocation, 2);
        expect(result.locationRatio, 2 / 3);
      });

      test('identifies peak day correctly', () {
        final photos = [
          _photo('1', DateTime(2024, 6, 1)),
          _photo('2', DateTime(2024, 6, 1)),
          _photo('3', DateTime(2024, 6, 1)),
          _photo('4', DateTime(2024, 6, 2)),
          _photo('5', DateTime(2024, 6, 3)),
          _photo('6', DateTime(2024, 6, 3)),
        ];
        final result = service.computeAnalytics(photos);
        expect(result.peakDayPhotos, 3);
        expect(result.peakDay, DateTime(2024, 6, 1));
      });

      test('computes longest streak correctly', () {
        final photos = [
          _photo('1', DateTime(2024, 6, 1)),
          _photo('2', DateTime(2024, 6, 2)),
          _photo('3', DateTime(2024, 6, 3)),
          _photo('4', DateTime(2024, 6, 5)),
          _photo('5', DateTime(2024, 6, 6)),
          _photo('6', DateTime(2024, 6, 7)),
        ];
        final result = service.computeAnalytics(photos);
        expect(result.longestStreak, 3);
      });

      test('computes daily counts correctly', () {
        final photos = [
          _photo('1', DateTime(2024, 6, 1)),
          _photo('2', DateTime(2024, 6, 1)),
          _photo('3', DateTime(2024, 6, 2)),
        ];
        final result = service.computeAnalytics(photos);
        expect(result.dailyCounts.length, 2);
        expect(result.dailyCounts.firstWhere((d) => d.date.day == 1).count, 2);
      });

      test('computes hourly distribution correctly', () {
        final photos = [
          _photo('1', DateTime(2024, 6, 1, 8, 0)),
          _photo('2', DateTime(2024, 6, 1, 8, 30)),
          _photo('3', DateTime(2024, 6, 1, 14, 0)),
        ];
        final result = service.computeAnalytics(photos);
        final hour8 = result.hourlyDistribution.firstWhere((h) => h.hour == 8);
        expect(hour8.count, 2);
      });

      test('average photos per day', () {
        final photos = [
          _photo('1', DateTime(2024, 6, 1)),
          _photo('2', DateTime(2024, 6, 1)),
          _photo('3', DateTime(2024, 6, 3)),
        ];
        final result = service.computeAnalytics(photos);
        expect(result.averagePhotosPerDay, greaterThan(0));
      });
    });

    group('generateHeatmap', () {
      test('returns empty heatmap for no matching photos', () {
        final photos = [_photo('1', DateTime(2023, 1, 1))];
        final result = service.generateHeatmap(photos, 2024);
        expect(result.year, 2024);
        expect(result.totalPhotos, 0);
      });

      test('generates heatmap for matching year', () {
        final photos = [
          _photo('1', DateTime(2024, 1, 1)),
          _photo('2', DateTime(2024, 6, 15)),
        ];
        final result = service.generateHeatmap(photos, 2024);
        expect(result.year, 2024);
        expect(result.totalPhotos, 2);
      });
    });

    group('peakDayCount', () {
      test('returns 0 for empty photos', () {
        expect(service.peakDayCount([]), 0);
      });

      test('returns max count for single day', () {
        final photos = [
          _photo('1', DateTime(2024, 6, 1)),
          _photo('2', DateTime(2024, 6, 1)),
        ];
        expect(service.peakDayCount(photos), 2);
      });
    });

    group('computeDailyCounts', () {
      test('returns sorted daily counts', () {
        final photos = [
          _photo('3', DateTime(2024, 6, 3)),
          _photo('1', DateTime(2024, 6, 1)),
          _photo('2', DateTime(2024, 6, 2)),
        ];
        final result = service.computeDailyCounts(photos);
        expect(result[0].date.day, 1);
        expect(result[1].date.day, 2);
        expect(result[2].date.day, 3);
      });
    });
  });
}

PhotoModel _photo(String id, DateTime dateTaken, {
  bool isScreenshot = false,
  double? lat,
  double? lng,
}) {
  return PhotoModel(
    id: id,
    localPath: '/path/$id.jpg',
    dateTaken: dateTaken,
    isScreenshot: isScreenshot,
    latitude: lat,
    longitude: lng,
  );
}
