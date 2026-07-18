import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/photo_provider.dart';
import '../../widgets/photo_thumbnail.dart';
import '../../widgets/stats_card.dart';
import '../../../core/utils/location_utils.dart';

class DayView extends ConsumerWidget {
  const DayView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final photosAsync = ref.watch(photosProvider);

    return photosAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (allPhotos) {
        final dayPhotos = allPhotos
            .where((p) =>
                p.dateTaken.year == selectedDate.year &&
                p.dateTaken.month == selectedDate.month &&
                p.dateTaken.day == selectedDate.day)
            .toList()
          ..sort((a, b) => b.dateTaken.compareTo(a.dateTaken));

        if (dayPhotos.isEmpty) {
          return const Center(child: Text('No photos on this day'));
        }

        final morning = dayPhotos.where((p) => p.dateTaken.hour < 12).length;
        final afternoon = dayPhotos.where((p) =>
            p.dateTaken.hour >= 12 && p.dateTaken.hour < 17).length;
        final evening = dayPhotos.where((p) => p.dateTaken.hour >= 17).length;
        final withLocation = dayPhotos.where((p) =>
            p.latitude != null && p.longitude != null).length;

        return RefreshIndicator(
          onRefresh: () => ref.read(photosProvider.notifier).scanPhotos(),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTimeDistribution(context, morning, afternoon, evening),
                      const SizedBox(height: 16),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          children: [
                            StatsCard(
                              title: 'Photos',
                              value: '${dayPhotos.length}',
                              icon: Icons.camera_alt,
                            ),
                            const SizedBox(width: 8),
                            StatsCard(
                              title: 'With GPS',
                              value: '$withLocation',
                              icon: Icons.location_on,
                            ),
                            const SizedBox(width: 8),
                            StatsCard(
                              title: 'Screenshots',
                              value: '${dayPhotos.where((p) => p.isScreenshot).length}',
                              icon: Icons.crop_original,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Timeline', style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final photo = dayPhotos[index];
                    final time = '${photo.dateTaken.hour.toString().padLeft(2, '0')}:'
                        '${photo.dateTaken.minute.toString().padLeft(2, '0')}';
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: PhotoThumbnail(
                          path: photo.localPath,
                          width: 56,
                          height: 56,
                        ),
                        title: Text(time,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          photo.latitude != null
                              ? locationLabel(photo.latitude!, photo.longitude!)
                              : '${photo.dateTaken.hour.toString().padLeft(2, '0')}:${photo.dateTaken.minute.toString().padLeft(2, '0')}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        trailing: photo.latitude != null
                            ? const Icon(Icons.location_on, size: 16)
                            : null,
                      ),
                    );
                  },
                  childCount: dayPhotos.length,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTimeDistribution(
      BuildContext context, int morning, int afternoon, int evening) {
    final total = morning + afternoon + evening;
    if (total == 0) return const SizedBox();

    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Time Distribution', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 24,
                child: Row(
                  children: [
                    Expanded(
                      flex: (morning * 100 ~/ total).clamp(1, 100),
                      child: Container(
                        color: const Color(0xFFFFB347),
                        child: Center(
                          child: Text('☀️ $morning',
                              style: const TextStyle(fontSize: 11, color: Colors.black87)),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: (afternoon * 100 ~/ total).clamp(1, 100),
                      child: Container(
                        color: const Color(0xFF6C63FF),
                        child: Center(
                          child: Text('🌤 $afternoon',
                              style: const TextStyle(fontSize: 11)),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: (evening * 100 ~/ total).clamp(1, 100),
                      child: Container(
                        color: const Color(0xFF1A1A2E),
                        child: Center(
                          child: Text('🌙 $evening',
                              style: const TextStyle(fontSize: 11)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _legendDot('Morning', const Color(0xFFFFB347)),
                  _legendDot('Afternoon', const Color(0xFF6C63FF)),
                  _legendDot('Evening', const Color(0xFF1A1A2E)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _legendDot(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(
          color: color, shape: BoxShape.circle,
        )),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
