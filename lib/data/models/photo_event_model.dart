import 'package:equatable/equatable.dart';
import 'photo_model.dart';

class PhotoEvent extends Equatable {
  final String id;
  final String title;
  final DateTime startDate;
  final DateTime endDate;
  final List<PhotoModel> photos;
  final double? centerLatitude;
  final double? centerLongitude;
  final String? locationName;

  const PhotoEvent({
    required this.id,
    required this.title,
    required this.startDate,
    required this.endDate,
    required this.photos,
    this.centerLatitude,
    this.centerLongitude,
    this.locationName,
  });

  int get photoCount => photos.length;

  Duration get duration => endDate.difference(startDate);

  String get durationLabel {
    final d = duration;
    if (d.inDays >= 1) return '${d.inDays}d';
    if (d.inHours >= 1) return '${d.inHours}h';
    return '${d.inMinutes}m';
  }

  double get averagePhotosPerDay {
    final days = duration.inDays.clamp(1, double.maxFinite.toInt()).toDouble();
    return photos.length / days;
  }

  PhotoEvent copyWith({
    String? id,
    String? title,
    DateTime? startDate,
    DateTime? endDate,
    List<PhotoModel>? photos,
    double? centerLatitude,
    double? centerLongitude,
    String? locationName,
  }) {
    return PhotoEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      photos: photos ?? this.photos,
      centerLatitude: centerLatitude ?? this.centerLatitude,
      centerLongitude: centerLongitude ?? this.centerLongitude,
      locationName: locationName ?? this.locationName,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'photoIds': photos.map((p) => p.id).toList(),
    'centerLatitude': centerLatitude,
    'centerLongitude': centerLongitude,
    'locationName': locationName,
    'photoCount': photoCount,
  };

  @override
  List<Object?> get props => [id, title, startDate, endDate, photos.length];
}
