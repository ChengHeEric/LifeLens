import 'package:flutter_test/flutter_test.dart';
import 'package:lifelens/data/models/photo_model.dart';

void main() {
  group('PhotoModel', () {
    final baseTime = DateTime(2024, 6, 15, 14, 30, 0);
    final photo = PhotoModel(
      id: 'photo_1',
      localPath: '/path/to/photo.jpg',
      dateTaken: baseTime,
      latitude: 37.7749,
      longitude: -122.4194,
      width: 4032,
      height: 3024,
      cameraMaker: 'Apple',
      cameraModel: 'iPhone 15',
      isScreenshot: false,
      isFrontCamera: false,
      fileSizeMB: 3.5,
      mimeType: 'image/jpeg',
      orientation: 1,
    );

    test('creates PhotoModel with correct values', () {
      expect(photo.id, 'photo_1');
      expect(photo.localPath, '/path/to/photo.jpg');
      expect(photo.dateTaken, baseTime);
      expect(photo.latitude, 37.7749);
      expect(photo.longitude, -122.4194);
      expect(photo.width, 4032);
      expect(photo.cameraMaker, 'Apple');
      expect(photo.fileSizeMB, 3.5);
    });

    test('copyWith preserves unchanged values', () {
      final copy = photo.copyWith(id: 'photo_2');
      expect(copy.id, 'photo_2');
      expect(copy.localPath, photo.localPath);
      expect(copy.dateTaken, photo.dateTaken);
    });

    test('copyWith overrides specified values', () {
      final newDate = DateTime(2025, 1, 1);
      final copy = photo.copyWith(dateTaken: newDate, isScreenshot: true);
      expect(copy.dateTaken, newDate);
      expect(copy.isScreenshot, true);
      expect(copy.id, photo.id);
    });

    test('equality works correctly', () {
      final same = PhotoModel(
        id: 'photo_1',
        localPath: '/path/to/photo.jpg',
        dateTaken: baseTime,
      );
      expect(photo, same);
    });

    test('inequality detects different id', () {
      final different = PhotoModel(
        id: 'photo_2',
        localPath: '/path/to/photo.jpg',
        dateTaken: baseTime,
      );
      expect(photo, isNot(different));
    });

    test('toJson produces correct map', () {
      final json = photo.toJson();
      expect(json['id'], 'photo_1');
      expect(json['localPath'], '/path/to/photo.jpg');
      expect(json['latitude'], 37.7749);
      expect(json['isScreenshot'], false);
      expect(json['fileSizeMB'], 3.5);
    });

    test('fromJson reconstructs object correctly', () {
      final json = photo.toJson();
      final fromJson = PhotoModel.fromJson(json);
      expect(fromJson.id, photo.id);
      expect(fromJson.localPath, photo.localPath);
      expect(fromJson.latitude, photo.latitude);
      expect(fromJson.isScreenshot, photo.isScreenshot);
    });

    test('fromJson handles null optional values', () {
      final json = {
        'id': 'photo_3',
        'localPath': '/path/photo.jpg',
        'dateTaken': '2024-06-15T14:30:00.000',
      };
      final result = PhotoModel.fromJson(json);
      expect(result.latitude, isNull);
      expect(result.cameraMaker, isNull);
      expect(result.isScreenshot, false);
      expect(result.width, 0);
    });
  });
}
