import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/photo_provider.dart';
import '../../widgets/animated_timeline.dart';

class YearView extends ConsumerWidget {
  const YearView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photosAsync = ref.watch(photosProvider);
    final years = ref.watch(availableYearsProvider);

    return photosAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 64, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 16),
            Text('Error loading photos', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => ref.read(photosProvider.notifier).scanPhotos(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
      data: (photos) {
        if (photos.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.photo_library_outlined, size: 80,
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5)),
                const SizedBox(height: 16),
                Text('No photos yet', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text('Tap refresh to scan your photo library',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant)),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => ref.read(photosProvider.notifier).scanPhotos(),
                  icon: const Icon(Icons.scanner),
                  label: const Text('Scan Photos'),
                ),
              ],
            ),
          );
        }

        if (years.isEmpty) {
          return const Center(child: Text('No years found'));
        }

        return RefreshIndicator(
          onRefresh: () => ref.read(photosProvider.notifier).scanPhotos(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: years.length,
            itemBuilder: (context, index) {
              final year = years[index];
              final yearPhotos = photos.where((p) => p.dateTaken.year == year).toList();
              return _YearCard(
                year: year,
                photoCount: yearPhotos.length,
                thumbnailPaths: yearPhotos.take(4).map((p) => p.localPath).toList(),
                onTap: () {
                  final months = yearPhotos.map((p) => p.dateTaken.month).toSet().toList()..sort();
                  final targetMonth = months.isNotEmpty ? months.first : 1;
                  ref.read(selectedDateProvider.notifier).state =
                      DateTime(year, targetMonth, 1);
                  ref.read(timelineViewModeProvider.notifier).state =
                      TimelineViewMode.month;
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _YearCard extends StatelessWidget {
  final int year;
  final int photoCount;
  final List<String> thumbnailPaths;
  final VoidCallback onTap;

  const _YearCard({
    required this.year,
    required this.photoCount,
    required this.thumbnailPaths,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('$year', style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  )),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$photoCount photos',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 80,
                child: Row(
                  children: [
                    if (thumbnailPaths.isNotEmpty)
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(thumbnailPaths[0]),
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: theme.colorScheme.surfaceContainerHighest,
                              child: const Icon(Icons.broken_image),
                            ),
                          ),
                        ),
                      ),
                    if (thumbnailPaths.length > 1) ...[
                      const SizedBox(width: 4),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(thumbnailPaths[1]),
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: theme.colorScheme.surfaceContainerHighest,
                              child: const Icon(Icons.broken_image),
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (thumbnailPaths.length > 2) ...[
                      const SizedBox(width: 4),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(thumbnailPaths[2]),
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: theme.colorScheme.surfaceContainerHighest,
                              child: const Icon(Icons.broken_image),
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (thumbnailPaths.length > 3) ...[
                      const SizedBox(width: 4),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(thumbnailPaths[3]),
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: theme.colorScheme.surfaceContainerHighest,
                              child: const Icon(Icons.broken_image),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: AnimatedTimeline(
                  year: year,
                  photoCount: photoCount,
                  height: 4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
