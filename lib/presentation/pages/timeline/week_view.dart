import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/photo_provider.dart';
import '../../widgets/photo_thumbnail.dart';
import '../../../core/utils/location_utils.dart';

class WeekView extends ConsumerWidget {
  const WeekView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final photosAsync = ref.watch(photosProvider);
    final weekStart = _weekStart(selectedDate);

    return photosAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (allPhotos) {
        final weekEnd = weekStart.add(const Duration(days: 7));
        final weekPhotos = allPhotos.where((p) =>
            p.dateTaken.isAfter(weekStart.subtract(const Duration(seconds: 1))) &&
            p.dateTaken.isBefore(weekEnd)).toList()
          ..sort((a, b) => b.dateTaken.compareTo(a.dateTaken));

        if (weekPhotos.isEmpty) {
          return const Center(child: Text('No photos this week'));
        }

        return RefreshIndicator(
          onRefresh: () => ref.read(photosProvider.notifier).scanPhotos(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: weekPhotos.length,
            itemBuilder: (context, index) {
              final photo = weekPhotos[index];
              final day = photo.dateTaken.day;
              final time = '${photo.dateTaken.hour.toString().padLeft(2, '0')}:${photo.dateTaken.minute.toString().padLeft(2, '0')}';
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  leading: PhotoThumbnail(path: photo.localPath, width: 56, height: 56),
                  title: Text('Day $day · $time', style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(photo.latitude != null
                      ? locationLabel(photo.latitude!, photo.longitude!)
                      : ''),
                  trailing: photo.latitude != null ? const Icon(Icons.location_on, size: 16) : null,
                  onTap: () {
                    ref.read(selectedDateProvider.notifier).state = photo.dateTaken;
                    ref.read(timelineViewModeProvider.notifier).state = TimelineViewMode.day;
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }

  DateTime _weekStart(DateTime date) {
    final diff = date.weekday - 1;
    return DateTime(date.year, date.month, date.day - diff);
  }
}
