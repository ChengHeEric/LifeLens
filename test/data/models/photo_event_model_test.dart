import 'package:flutter_test/flutter_test.dart';
import 'package:lifelens/data/models/photo_model.dart';
import 'package:lifelens/data/models/photo_event_model.dart';

void main() {
  group('PhotoEvent', () {
    final photos = [
      PhotoModel(id: '1', localPath: '/a.jpg', dateTaken: DateTime(2024, 6, 15, 10, 0)),
      PhotoModel(id: '2', localPath: '/b.jpg', dateTaken: DateTime(2024, 6, 15, 12, 0)),
      PhotoModel(id: '3', localPath: '/c.jpg', dateTaken: DateTime(2024, 6, 16, 14, 0)),
    ];

    final event = PhotoEvent(
      id: 'event_1',
      title: 'Test Event',
      startDate: DateTime(2024, 6, 15),
      endDate: DateTime(2024, 6, 16),
      photos: photos,
      centerLatitude: 37.7749,
      centerLongitude: -122.4194,
      locationName: 'San Francisco',
    );

    test('creates event with correct values', () {
      expect(event.id, 'event_1');
      expect(event.title, 'Test Event');
      expect(event.photoCount, 3);
      expect(event.locationName, 'San Francisco');
    });

    test('duration returns correct difference', () {
      expect(event.duration.inDays, 1);
    });

    test('durationLabel returns days for multi-day events', () {
      expect(event.durationLabel, '1d');
    });

    test('durationLabel returns hours for same-day events', () {
      final sameDay = PhotoEvent(
        id: 'e1',
        title: 'Short',
        startDate: DateTime(2024, 6, 15, 10, 0),
        endDate: DateTime(2024, 6, 15, 14, 0),
        photos: [photos[0]],
      );
      expect(sameDay.durationLabel, '4h');
    });

    test('averagePhotosPerDay calculates correctly', () {
      expect(event.averagePhotosPerDay, 3.0);
    });

    test('copyWith preserves values', () {
      final copy = event.copyWith(title: 'New Title');
      expect(copy.title, 'New Title');
      expect(copy.id, event.id);
    });

    test('toJson contains expected keys', () {
      final json = event.toJson();
      expect(json['id'], 'event_1');
      expect(json['photoIds'], isA<List>());
      expect((json['photoIds'] as List).length, 3);
    });

    test('equality based on id, title, dates', () {
      final same = PhotoEvent(
        id: 'event_1',
        title: 'Test Event',
        startDate: DateTime(2024, 6, 15),
        endDate: DateTime(2024, 6, 16),
        photos: photos,
      );
      expect(event, same);
    });

    test('copyWith null fields keeps original values', () {
      final copy = event.copyWith();
      expect(copy.id, event.id);
      expect(copy.title, event.title);
      expect(copy.photoCount, event.photoCount);
    });
  });
}
