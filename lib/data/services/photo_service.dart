import 'dart:io';
import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:exif/exif.dart';
import '../models/photo_model.dart';
// ignore_for_file: depend_on_referenced_packages

abstract class PhotoService {
  Future<List<PhotoModel>> scanPhotos();
  Future<PhotoModel?> getPhotoMetadata(String path);
  Future<File?> getThumbnail(String photoId, {int width = 200, int height = 200});
  Future<int> getTotalPhotoCount();
  Stream<double> get scanProgress;
}

class PhotoServiceImpl implements PhotoService {
  final List<PhotoModel> _cache = [];
  final StreamController<double> _progressController = StreamController<double>.broadcast();

  @override
  Stream<double> get scanProgress => _progressController.stream;

  @override
  Future<List<PhotoModel>> scanPhotos() async {
    _cache.clear();
    final photos = <PhotoModel>[];

    try {
      var state = await PhotoManager.requestPermissionExtend(
        requestOption: const PermissionRequestOption(
          androidPermission: AndroidPermission(
            type: RequestType.common,
            mediaLocation: true,
          ),
        ),
      );
      if (!state.hasAccess) {
        debugPrint('PhotoManager: permission denied');
        return photos;
      }

      final albums = await PhotoManager.getAssetPathList(
        type: RequestType.image,
        filterOption: FilterOptionGroup(
          orders: [OrderOption(type: OrderOptionType.createDate)],
        ),
      );

      final albumFutures = albums.map((album) async {
        final count = await album.assetCountAsync;
        final entities = await album.getAssetListRange(start: 0, end: count);
        final batch = <PhotoModel>[];
        for (final entity in entities) {
          final file = await entity.file;
          if (file == null) continue;
          final title = entity.title ?? '';
          if (title.toLowerCase().contains('screenshot')) continue;
          final cameraModel = await _readCameraModel(file);
          double? exifLat;
          double? exifLng;
          try {
            final raf = await file.open(mode: FileMode.read);
            final header = await raf.read(65536);
            await raf.close();
            final exif = await readExifFromBytes(header);
            final latRef = exif['GPS GPSLatitudeRef']?.printable ?? '';
            final lonRef = exif['GPS GPSLongitudeRef']?.printable ?? '';
            final latTag = exif['GPS GPSLatitude'];
            final lonTag = exif['GPS GPSLongitude'];
            if (latTag != null && lonTag != null) {
              final latParts = _parseRatios(latTag.values);
              final lonParts = _parseRatios(lonTag.values);
              if (latParts != null && lonParts != null) {
                exifLat = latParts[0] + latParts[1] / 60 + latParts[2] / 3600;
                exifLng = lonParts[0] + lonParts[1] / 60 + lonParts[2] / 3600;
                if (latRef == 'S') exifLat = -exifLat;
                if (lonRef == 'W') exifLng = -exifLng;
              }
            }
          } catch (_) {}
          batch.add(PhotoModel(
            id: entity.id,
            localPath: file.path,
            dateTaken: entity.createDateTime,
            latitude: entity.latLng?.latitude ?? exifLat,
            longitude: entity.latLng?.longitude ?? exifLng,
            width: entity.width,
            height: entity.height,
            isScreenshot: false,
            cameraModel: cameraModel,
            mimeType: entity.mimeType,
          ));
        }
        return batch;
      });
      final results = await Future.wait(albumFutures);
      for (final batch in results) {
        photos.addAll(batch);
      }
      final withGps = photos.where((p) => p.latitude != null).length;
      debugPrint('PhotoManager: ${photos.length} photos ($withGps with GPS)');
    } catch (e, st) {
      debugPrint('PhotoManager: error: $e');
    }

    _cache.addAll(photos);
    _progressController.add(1.0);
    return photos;
  }

  List<double>? _parseRatios(IfdValues values) {
    final ratios = values.toList();
    if (ratios.length < 3) return null;
    try {
      return ratios.map((r) {
        if (r is Ratio) return r.numerator / r.denominator;
        return (r as num).toDouble();
      }).toList();
    } catch (_) {
      return null;
    }
  }

  Future<String?> _readCameraModel(File file) async {
    try {
      final raf = await file.open(mode: FileMode.read);
      final header = await raf.read(65536);
      await raf.close();
      final data = await readExifFromBytes(header);
      final make = data['IFD0 Make']?.printable ?? '';
      final model = data['IFD0 Model']?.printable ?? '';
      if (model.isNotEmpty) return make.isNotEmpty ? '$make $model' : model;
      return make.isNotEmpty ? make : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<PhotoModel?> getPhotoMetadata(String path) async {
    try {
      final file = File(path);
      if (!await file.exists()) return null;
      final stat = await file.stat();
      final fileName = path.split('/').last;

      return PhotoModel(
        id: path.hashCode.toString(),
        localPath: path,
        dateTaken: stat.modified,
        isScreenshot: fileName.toLowerCase().contains('screenshot'),
        fileSizeMB: stat.size / (1024 * 1024),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<File?> getThumbnail(String photoId, {int width = 200, int height = 200}) async {
    final cached = _cache.where((p) => p.id == photoId).firstOrNull;
    if (cached != null) {
      final file = File(cached.localPath);
      if (await file.exists()) return file;
    }
    return null;
  }

  @override
  Future<int> getTotalPhotoCount() async {
    try {
      final result = await PhotoManager.requestPermissionExtend();
      if (!result.isAuth) return 0;
      final albums = await PhotoManager.getAssetPathList(type: RequestType.image);
      int total = 0;
      for (final album in albums) {
        total += await album.assetCountAsync;
      }
      return total;
    } catch (_) {
      return 0;
    }
  }

  void dispose() {
    _progressController.close();
  }
}
