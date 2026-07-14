import '../models/photo_model.dart';
import '../models/analytics_model.dart';

class AnalyticsService {
  PhotoAnalytics computeAnalytics(List<PhotoModel> photos) {
    if (photos.isEmpty) {
      final now = DateTime.now();
      return PhotoAnalytics(
        totalPhotos: 0,
        totalScreenshots: 0,
        totalCameraPhotos: 0,
        totalFrontCamera: 0,
        totalBackCamera: 0,
        photosWithLocation: 0,
        daysWithPhotos: 0,
        totalDays: 0,
        averagePhotosPerDay: 0,
        averagePhotosPerWeek: 0,
        averagePhotosPerMonth: 0,
        firstPhotoDate: now,
        lastPhotoDate: now,
        photosByHour: {},
        photosByDayOfWeek: {},
        photosByMonth: {},
        photosByYear: {},
        dailyCounts: [],
        hourlyDistribution: [],
        peakDayPhotos: 0,
        peakDay: null,
        longestStreak: 0,
      );
    }

    final sorted = List<PhotoModel>.from(photos)..sort((a, b) => a.dateTaken.compareTo(b.dateTaken));

    final firstDate = sorted.first.dateTaken;
    final lastDate = sorted.last.dateTaken;
    final totalDays = lastDate.difference(firstDate).inDays.clamp(1, double.maxFinite.toInt());

    int totalScreenshots = 0;
    int totalFront = 0;
    int totalBack = 0;
    int photosWithLoc = 0;
    final Map<String, int> byHour = {};
    final Map<String, int> byDayOfWeek = {};
    final Map<String, int> byMonth = {};
    final Map<String, int> byYear = {};
    final Map<int, Map<int, int>> weekDayCount = {};
    final Map<String, int> dailyMap = {};

    for (final photo in photos) {
      if (photo.isScreenshot) totalScreenshots++;
      if (photo.isFrontCamera) totalFront++;
      if (!photo.isFrontCamera && !photo.isScreenshot) totalBack++;
      if (photo.latitude != null && photo.longitude != null) photosWithLoc++;

      final hourKey = '${photo.dateTaken.hour.toString().padLeft(2, '0')}:00';
      byHour[hourKey] = (byHour[hourKey] ?? 0) + 1;

      final dowKey = _dayOfWeekName(photo.dateTaken.weekday);
      byDayOfWeek[dowKey] = (byDayOfWeek[dowKey] ?? 0) + 1;

      final monthKey = '${photo.dateTaken.year}-${photo.dateTaken.month.toString().padLeft(2, '0')}';
      byMonth[monthKey] = (byMonth[monthKey] ?? 0) + 1;

      final yearKey = photo.dateTaken.year.toString();
      byYear[yearKey] = (byYear[yearKey] ?? 0) + 1;

      final dayKey = _dateKey(photo.dateTaken);
      dailyMap[dayKey] = (dailyMap[dayKey] ?? 0) + 1;

      _addToHeatmap(weekDayCount, photo.dateTaken);
    }

    final dailyCounts = dailyMap.entries.map((e) {
      final parts = e.key.split('-');
      return DailyPhotoCount(
        date: DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2])),
        count: e.value,
      );
    }).toList()..sort((a, b) => a.date.compareTo(b.date));

    final hourlyDist = byHour.entries.map((e) {
      final hour = int.parse(e.key.split(':')[0]);
      return HourlyDistribution(hour: hour, count: e.value);
    }).toList()..sort((a, b) => a.hour.compareTo(b.hour));

    final peakEntry = dailyMap.entries.fold<MapEntry<String, int>?>(null, (max, e) {
      if (max == null || e.value > max.value) return e;
      return max;
    });

    final pkDate = peakEntry != null ? _parseDateKey(peakEntry.key) : null;
    final pkCount = peakEntry?.value ?? 0;
    final daysWithPhotos = dailyMap.length;

    final sortedKeys = dailyMap.keys.toList()..sort();
    int longestStreak = _computeLongestStreak(sortedKeys);

    return PhotoAnalytics(
      totalPhotos: photos.length,
      totalScreenshots: totalScreenshots,
      totalCameraPhotos: photos.length - totalScreenshots,
      totalFrontCamera: totalFront,
      totalBackCamera: totalBack,
      photosWithLocation: photosWithLoc,
      daysWithPhotos: daysWithPhotos,
      totalDays: totalDays,
      averagePhotosPerDay: photos.length / totalDays,
      averagePhotosPerWeek: photos.length / (totalDays / 7).clamp(1, double.maxFinite.toDouble()),
      averagePhotosPerMonth: photos.length / (totalDays / 30).clamp(1, double.maxFinite.toDouble()),
      firstPhotoDate: firstDate,
      lastPhotoDate: lastDate,
      photosByHour: byHour,
      photosByDayOfWeek: byDayOfWeek,
      photosByMonth: byMonth,
      photosByYear: byYear,
      dailyCounts: dailyCounts,
      hourlyDistribution: hourlyDist,
      peakDayPhotos: pkCount,
      peakDay: pkDate,
      longestStreak: longestStreak,
    );
  }

  HeatmapData generateHeatmap(List<PhotoModel> photos, int year) {
    final weekDayCount = <int, Map<int, int>>{};
    final yearPhotos = photos.where((p) => p.dateTaken.year == year);
    for (final photo in yearPhotos) {
      _addToHeatmap(weekDayCount, photo.dateTaken);
    }
    return HeatmapData(year: year, weekDayCount: weekDayCount);
  }

  int peakDayCount(List<PhotoModel> photos) {
    if (photos.isEmpty) return 0;
    final daily = <String, int>{};
    for (final p in photos) {
      final key = _dateKey(p.dateTaken);
      daily[key] = (daily[key] ?? 0) + 1;
    }
    return daily.values.fold(0, (max, v) => v > max ? v : max);
  }

  List<DailyPhotoCount> computeDailyCounts(List<PhotoModel> photos) {
    final daily = <String, int>{};
    for (final p in photos) {
      final key = _dateKey(p.dateTaken);
      daily[key] = (daily[key] ?? 0) + 1;
    }
    return daily.entries.map((e) {
      final parts = e.key.split('-');
      return DailyPhotoCount(
        date: DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2])),
        count: e.value,
      );
    }).toList()..sort((a, b) => a.date.compareTo(b.date));
  }

  void _addToHeatmap(Map<int, Map<int, int>> weekDayCount, DateTime date) {
    final weekNum = _getWeekNumber(date);
    final weekday = date.weekday;
    weekDayCount.putIfAbsent(weekNum, () => {});
    weekDayCount[weekNum]![weekday] = (weekDayCount[weekNum]![weekday] ?? 0) + 1;
  }

  int _getWeekNumber(DateTime date) {
    final firstDayOfYear = DateTime(date.year, 1, 1);
    final days = date.difference(firstDayOfYear).inDays;
    return ((days - firstDayOfYear.weekday + 10) / 7).floor() + 1;
  }

  int _computeLongestStreak(List<String> sortedDateKeys) {
    if (sortedDateKeys.isEmpty) return 0;
    int longest = 1;
    int current = 1;
    for (int i = 1; i < sortedDateKeys.length; i++) {
      final prev = _parseDateKey(sortedDateKeys[i - 1]);
      final curr = _parseDateKey(sortedDateKeys[i]);
      if (curr != null && prev != null) {
        final diff = curr.difference(prev).inDays;
        if (diff == 1) {
          current++;
          if (current > longest) longest = current;
        } else {
          current = 1;
        }
      }
    }
    return longest;
  }

  String _dateKey(DateTime date) => '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  DateTime? _parseDateKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return null;
    return DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
  }

  String _dayOfWeekName(int weekday) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[weekday - 1];
  }
}
