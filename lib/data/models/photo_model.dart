import 'package:equatable/equatable.dart';

class PhotoModel extends Equatable {
  final String id;
  final String localPath;
  final DateTime dateTaken;
  final double? latitude;
  final double? longitude;
  final int width;
  final int height;
  final String? cameraMaker;
  final String? cameraModel;
  final bool isScreenshot;
  final bool isFrontCamera;
  final double? fileSizeMB;
  final String? mimeType;
  final int? orientation;

  const PhotoModel({
    required this.id,
    required this.localPath,
    required this.dateTaken,
    this.latitude,
    this.longitude,
    this.width = 0,
    this.height = 0,
    this.cameraMaker,
    this.cameraModel,
    this.isScreenshot = false,
    this.isFrontCamera = false,
    this.fileSizeMB,
    this.mimeType,
    this.orientation,
  });

  PhotoModel copyWith({
    String? id,
    String? localPath,
    DateTime? dateTaken,
    double? latitude,
    double? longitude,
    int? width,
    int? height,
    String? cameraMaker,
    String? cameraModel,
    bool? isScreenshot,
    bool? isFrontCamera,
    double? fileSizeMB,
    String? mimeType,
    int? orientation,
  }) {
    return PhotoModel(
      id: id ?? this.id,
      localPath: localPath ?? this.localPath,
      dateTaken: dateTaken ?? this.dateTaken,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      width: width ?? this.width,
      height: height ?? this.height,
      cameraMaker: cameraMaker ?? this.cameraMaker,
      cameraModel: cameraModel ?? this.cameraModel,
      isScreenshot: isScreenshot ?? this.isScreenshot,
      isFrontCamera: isFrontCamera ?? this.isFrontCamera,
      fileSizeMB: fileSizeMB ?? this.fileSizeMB,
      mimeType: mimeType ?? this.mimeType,
      orientation: orientation ?? this.orientation,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'localPath': localPath,
    'dateTaken': dateTaken.toIso8601String(),
    'latitude': latitude,
    'longitude': longitude,
    'width': width,
    'height': height,
    'cameraMaker': cameraMaker,
    'cameraModel': cameraModel,
    'isScreenshot': isScreenshot,
    'isFrontCamera': isFrontCamera,
    'fileSizeMB': fileSizeMB,
    'mimeType': mimeType,
    'orientation': orientation,
  };

  factory PhotoModel.fromJson(Map<String, dynamic> json) => PhotoModel(
    id: json['id'] as String,
    localPath: json['localPath'] as String,
    dateTaken: DateTime.parse(json['dateTaken'] as String),
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
    width: json['width'] as int? ?? 0,
    height: json['height'] as int? ?? 0,
    cameraMaker: json['cameraMaker'] as String?,
    cameraModel: json['cameraModel'] as String?,
    isScreenshot: json['isScreenshot'] as bool? ?? false,
    isFrontCamera: json['isFrontCamera'] as bool? ?? false,
    fileSizeMB: (json['fileSizeMB'] as num?)?.toDouble(),
    mimeType: json['mimeType'] as String?,
    orientation: json['orientation'] as int?,
  );

  @override
  List<Object?> get props => [id, localPath, dateTaken];
}
