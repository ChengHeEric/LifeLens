import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/photo_model.dart';
import '../../data/models/photo_event_model.dart';
import '../../data/models/analytics_model.dart';
import '../../data/repositories/photo_repository.dart';
import '../../data/services/photo_service.dart';
import '../../data/services/analytics_service.dart';
import '../../data/services/clustering_service.dart';

final photoServiceProvider = Provider<PhotoService>((ref) {
  return PhotoServiceImpl();
});

final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService();
});

final clusteringServiceProvider = Provider<ClusteringService>((ref) {
  return const ClusteringService();
});

final photoRepositoryProvider = Provider<PhotoRepository>((ref) {
  // In real app we'd inject Hive box here
  throw UnimplementedError('Must override with Hive box');
});

final photosProvider = StateNotifierProvider<PhotosNotifier, AsyncValue<List<PhotoModel>>>((ref) {
  return PhotosNotifier(ref);
});

final currentViewPhotosProvider = StateNotifierProvider<CurrentViewPhotosNotifier, AsyncValue<List<PhotoModel>>>((ref) {
  return CurrentViewPhotosNotifier(ref);
});

final selectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

final timelineViewModeProvider = StateProvider<TimelineViewMode>((ref) => TimelineViewMode.year);

enum TimelineViewMode { year, month, week, day }

final selectedYearProvider = StateProvider<int?>((ref) => null);

class PhotosNotifier extends StateNotifier<AsyncValue<List<PhotoModel>>> {
  final Ref _ref;

  PhotosNotifier(this._ref) : super(const AsyncValue.loading());

  Future<void> scanPhotos() async {
    state = const AsyncValue.loading();
    try {
      final service = _ref.read(photoServiceProvider);
      final photos = await service.scanPhotos();
      state = AsyncValue.data(photos);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void setPhotos(List<PhotoModel> photos) {
    state = AsyncValue.data(photos);
  }
}

class CurrentViewPhotosNotifier extends StateNotifier<AsyncValue<List<PhotoModel>>> {
  final Ref _ref;

  CurrentViewPhotosNotifier(this._ref) : super(const AsyncValue.data([]));

  void loadForDay(DateTime date) {
    state = const AsyncValue.loading();
    final photosState = _ref.read(photosProvider);
    photosState.whenData((photos) {
      final filtered = photos.where((p) =>
          p.dateTaken.year == date.year &&
          p.dateTaken.month == date.month &&
          p.dateTaken.day == date.day).toList()
        ..sort((a, b) => b.dateTaken.compareTo(a.dateTaken));
      state = AsyncValue.data(filtered);
    });
  }

  void loadForMonth(int year, int month) {
    state = const AsyncValue.loading();
    final photosState = _ref.read(photosProvider);
    photosState.whenData((photos) {
      final filtered = photos.where((p) =>
          p.dateTaken.year == year && p.dateTaken.month == month).toList()
        ..sort((a, b) => b.dateTaken.compareTo(a.dateTaken));
      state = AsyncValue.data(filtered);
    });
  }

  void loadForYear(int year) {
    state = const AsyncValue.loading();
    final photosState = _ref.read(photosProvider);
    photosState.whenData((photos) {
      final filtered = photos.where((p) => p.dateTaken.year == year).toList()
        ..sort((a, b) => b.dateTaken.compareTo(a.dateTaken));
      state = AsyncValue.data(filtered);
    });
  }
}

final analyticsProvider = Provider<PhotoAnalytics?>((ref) {
  final photosState = ref.watch(photosProvider);
  return photosState.whenOrNull(
    data: (photos) {
      if (photos.isEmpty) return null;
      return AnalyticsService().computeAnalytics(photos);
    },
  );
});

final eventsProvider = Provider<List<PhotoEvent>>((ref) {
  final photosState = ref.watch(photosProvider);
  return photosState.whenOrNull(
    data: (photos) {
      if (photos.isEmpty) return [];
      return const ClusteringService().clusterByTimeAndLocation(photos);
    },
  ) ?? [];
});

final heatmapProvider = Provider.family<HeatmapData, int>((ref, year) {
  final photosState = ref.watch(photosProvider);
  return photosState.whenOrNull(
    data: (photos) {
      return AnalyticsService().generateHeatmap(photos, year);
    },
  ) ?? HeatmapData(year: year, weekDayCount: {});
});

final availableYearsProvider = Provider<List<int>>((ref) {
  final photosState = ref.watch(photosProvider);
  return photosState.whenOrNull(
    data: (photos) {
      final years = photos.map((p) => p.dateTaken.year).toSet().toList();
      years.sort();
      return years;
    },
  ) ?? [];
});
