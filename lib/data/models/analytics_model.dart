import 'package:equatable/equatable.dart';

class PhotoAnalytics extends Equatable {
  final int totalPhotos;
  final int totalScreenshots;
  final int totalCameraPhotos;
  final int totalFrontCamera;
  final int totalBackCamera;
  final int photosWithLocation;
  final int daysWithPhotos;
  final int totalDays;

  final double averagePhotosPerDay;
  final double averagePhotosPerWeek;
  final double averagePhotosPerMonth;

  final DateTime firstPhotoDate;
  final DateTime lastPhotoDate;

  final Map<String, int> photosByHour;
  final Map<String, int> photosByDayOfWeek;
  final Map<String, int> photosByMonth;
  final Map<String, int> photosByYear;

  final List<DailyPhotoCount> dailyCounts;
  final List<HourlyDistribution> hourlyDistribution;

  final int peakDayPhotos;
  final DateTime? peakDay;
  final int longestStreak;

  const PhotoAnalytics({
    required this.totalPhotos,
    required this.totalScreenshots,
    required this.totalCameraPhotos,
    required this.totalFrontCamera,
    required this.totalBackCamera,
    required this.photosWithLocation,
    required this.daysWithPhotos,
    required this.totalDays,
    required this.averagePhotosPerDay,
    required this.averagePhotosPerWeek,
    required this.averagePhotosPerMonth,
    required this.firstPhotoDate,
    required this.lastPhotoDate,
    required this.photosByHour,
    required this.photosByDayOfWeek,
    required this.photosByMonth,
    required this.photosByYear,
    required this.dailyCounts,
    required this.hourlyDistribution,
    required this.peakDayPhotos,
    required this.peakDay,
    required this.longestStreak,
  });

  double get screenshotRatio =>
      totalPhotos > 0 ? totalScreenshots / totalPhotos : 0;

  double get frontCameraRatio =>
      totalCameraPhotos > 0 ? totalFrontCamera / totalCameraPhotos : 0;

  double get locationRatio =>
      totalPhotos > 0 ? photosWithLocation / totalPhotos : 0;

  @override
  List<Object?> get props => [
    totalPhotos,
    totalScreenshots,
    totalCameraPhotos,
    firstPhotoDate,
    lastPhotoDate,
  ];
}

class DailyPhotoCount extends Equatable {
  final DateTime date;
  final int count;

  const DailyPhotoCount({required this.date, required this.count});

  @override
  List<Object?> get props => [date, count];
}

class HourlyDistribution extends Equatable {
  final int hour;
  final int count;

  const HourlyDistribution({required this.hour, required this.count});

  @override
  List<Object?> get props => [hour, count];
}

class HeatmapData extends Equatable {
  final int year;
  final Map<int, Map<int, int>> weekDayCount;

  const HeatmapData({required this.year, required this.weekDayCount});

  int get maxCount {
    int max = 0;
    for (final week in weekDayCount.values) {
      for (final count in week.values) {
        if (count > max) max = count;
      }
    }
    return max;
  }

  int get totalPhotos {
    int total = 0;
    for (final week in weekDayCount.values) {
      for (final count in week.values) {
        total += count;
      }
    }
    return total;
  }

  @override
  List<Object?> get props => [year, weekDayCount];
}

class MonthlyTrend extends Equatable {
  final String month;
  final DateTime date;
  final int count;

  const MonthlyTrend({required this.month, required this.date, required this.count});

  @override
  List<Object?> get props => [month, date, count];
}
