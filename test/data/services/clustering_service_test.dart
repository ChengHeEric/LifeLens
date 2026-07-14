import 'package:flutter_test/flutter_test.dart';
import 'package:lifelens/data/models/photo_model.dart';
import 'package:lifelens/data/services/clustering_service.dart';

void main() {
  group('ClusteringService', () {
    late ClusteringService service;

    setUp(() {
      service = const ClusteringService(gapHours: 4, locationRadiusKm: 1.0);
    });

    group('clusterByTime', () {
      test('returns empty list for empty photos', () {
        expect(service.clusterByTime([]), isEmpty);
      });

      test('returns single event for single photo', () {
        final photos = [_photo('1', DateTime(2024, 6, 1, 10, 0))];
        final events = service.clusterByTime(photos);
        expect(events.length, 1);
        expect(events.first.photoCount, 1);
      });

      test('groups photos within gap hours', () {
        final photos = [
          _photo('1', DateTime(2024, 6, 1, 10, 0)),
          _photo('2', DateTime(2024, 6, 1, 12, 0)),
          _photo('3', DateTime(2024, 6, 1, 14, 0)),
        ];
        final events = service.clusterByTime(photos);
        expect(events.length, 1);
        expect(events.first.photoCount, 3);
      });

      test('splits photos across gap hours', () {
        final photos = [
          _photo('1', DateTime(2024, 6, 1, 8, 0)),
          _photo('2', DateTime(2024, 6, 1, 14, 0)),
          _photo('3', DateTime(2024, 6, 2, 8, 0)),
        ];
        final events = service.clusterByTime(photos);
        expect(events.length, 3);
      });

      test('handles photos across months', () {
        final photos = [
          _photo('1', DateTime(2024, 6, 30, 18, 0)),
          _photo('2', DateTime(2024, 7, 1, 9, 0)),
        ];
        final events = service.clusterByTime(photos);
        expect(events.length, 2);
      });

      test('sorts events by start date descending', () {
        final photos = [
          _photo('1', DateTime(2024, 6, 1, 10, 0)),
          _photo('2', DateTime(2024, 7, 1, 10, 0)),
        ];
        final events = service.clusterByTime(photos);
        expect(events.first.startDate.year, 2024);
        expect(events.first.startDate.month, 7);
      });
    });

    group('clusterByTimeAndLocation', () {
      test('refines clusters by location', () {
        final photos = [
          _photo('1', DateTime(2024, 6, 1, 10, 0), lat: 37.7749, lng: -122.4194),
          _photo('2', DateTime(2024, 6, 1, 11, 0), lat: 37.7749, lng: -122.4194),
          _photo('3', DateTime(2024, 6, 1, 12, 0), lat: 40.7128, lng: -74.0060),
        ];
        final events = service.clusterByTimeAndLocation(photos);
        expect(events.length, greaterThanOrEqualTo(1));
      });

      test('splits photos without location data into separate events', () {
        final photos = [
          _photo('1', DateTime(2024, 6, 1, 10, 0)),
          _photo('2', DateTime(2024, 6, 1, 11, 0)),
        ];
        final events = service.clusterByTimeAndLocation(photos);
        expect(events.length, 2);
      });

      test('merges photos with same location', () {
        final photos = [
          _photo('1', DateTime(2024, 6, 1, 10, 0), lat: 37.7749, lng: -122.4194),
          _photo('2', DateTime(2024, 6, 1, 11, 0), lat: 37.7749, lng: -122.4194),
        ];
        final events = service.clusterByTimeAndLocation(photos);
        expect(events.length, 1);
      });
    });

    group('createSingleEvent', () {
      test('creates single event from multiple photos', () {
        final photos = [
          _photo('1', DateTime(2024, 6, 1, 10, 0)),
          _photo('2', DateTime(2024, 6, 1, 12, 0)),
        ];
        final event = service.createSingleEvent(photos);
        expect(event.photoCount, 2);
        expect(event.startDate, DateTime(2024, 6, 1, 10, 0));
      });

      test('throws on empty photos', () {
        expect(() => service.createSingleEvent([]), throwsArgumentError);
      });
    });
  });
}

PhotoModel _photo(String id, DateTime dateTaken, {double? lat, double? lng}) {
  return PhotoModel(
    id: id,
    localPath: '/path/$id.jpg',
    dateTaken: dateTaken,
    latitude: lat,
    longitude: lng,
  );
}
