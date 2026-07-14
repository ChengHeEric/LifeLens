import 'dart:io';
import 'dart:async';
import 'package:photo_manager/photo_manager.dart';
import '../models/photo_model.dart';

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
      final result = await PhotoManager.requestPermissionExtend();
      if (!result.isAuth) return photos;

      final albums = await PhotoManager.getAssetPathList(
        type: RequestType.image,
        filterOption: FilterOptionGroup(
          orders: [OrderOption(type: OrderOptionType.createDate)],
        ),
      );

      int totalProcessed = 0;
      int totalCount = 0;
      for (final a in albums) {
        totalCount += await a.assetCountAsync;
      }
      for (final album in albums) {
        final count = await album.assetCountAsync;
        final entities = await album.getAssetListRange(start: 0, end: count);
        for (final entity in entities) {
          final file = await entity.file;
          if (file == null) continue;

          final photo = await _extractPhotoData(entity, file);
          if (photo != null) photos.add(photo);

          totalProcessed++;
          if (totalProcessed % 10 == 0 && totalCount > 0) {
            _progressController.add(totalProcessed / totalCount);
          }
        }
      }
    } catch (_) {}

    _cache.addAll(photos);
    _progressController.add(1.0);
    return photos;
  }

  Future<PhotoModel?> _extractPhotoData(AssetEntity entity, File file) async {
    try {
      final stat = await file.stat();
      final title = entity.title ?? '';

      double? lat;
      double? lng;
      if (entity.latLng != null) {
        lat = entity.latLng!.latitude;
        lng = entity.latLng!.longitude;
      }

      return PhotoModel(
        id: entity.id,
        localPath: file.path,
        dateTaken: entity.createDateTime,
        latitude: lat,
        longitude: lng,
        width: entity.width,
        height: entity.height,
        isScreenshot: title.toLowerCase().contains('screenshot'),
        fileSizeMB: stat.size / (1024 * 1024),
        mimeType: entity.mimeType,
      );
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
