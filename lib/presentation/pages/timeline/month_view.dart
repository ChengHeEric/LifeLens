import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/photo_provider.dart';
import '../../widgets/photo_thumbnail.dart';

class MonthView extends ConsumerWidget {
  const MonthView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final photosAsync = ref.watch(photosProvider);

    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity == null) return;
        if (details.primaryVelocity! < 0) {
          ref.read(selectedDateProvider.notifier).state =
              DateTime(selectedDate.year, selectedDate.month + 1, 1);
        } else {
          ref.read(selectedDateProvider.notifier).state =
              DateTime(selectedDate.year, selectedDate.month - 1, 1);
        }
      },
      child: photosAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (allPhotos) {
        final monthPhotos = allPhotos
            .where((p) =>
                p.dateTaken.year == selectedDate.year &&
                p.dateTaken.month == selectedDate.month)
            .toList()
          ..sort((a, b) => b.dateTaken.compareTo(a.dateTaken));

        if (monthPhotos.isEmpty) {
          return const Center(child: Text('No photos this month'));
        }

        final dailyCounts = <int, int>{};
        for (final p in monthPhotos) {
          dailyCounts[p.dateTaken.day] = (dailyCounts[p.dateTaken.day] ?? 0) + 1;
        }

        return RefreshIndicator(
          onRefresh: () => ref.read(photosProvider.notifier).scanPhotos(),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _CalendarHeatmap(
                  selectedDate: selectedDate,
                  dailyCounts: dailyCounts,
                  onDayTap: (day) {
                    ref.read(selectedDateProvider.notifier).state =
                        DateTime(selectedDate.year, selectedDate.month, day);
                    ref.read(timelineViewModeProvider.notifier).state =
                        TimelineViewMode.week;
                  },
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    'Days with photos',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final day = dailyCounts.keys.toList()..sort((a, b) => b.compareTo(a));
                    final d = day[index];
                    final dayPhotos = monthPhotos
                        .where((p) => p.dateTaken.day == d)
                        .toList();
                    return _DayCard(
                      day: d,
                      month: selectedDate.month,
                      year: selectedDate.year,
                      photos: dayPhotos,
                      onTap: () {
                        ref.read(selectedDateProvider.notifier).state =
                            DateTime(selectedDate.year, selectedDate.month, d);
                        ref.read(timelineViewModeProvider.notifier).state =
                            TimelineViewMode.week;
                      },
                    );
                  },
                  childCount: dailyCounts.length,
                ),
              ),
            ],
          ),
        );
      },
    ),
    );
  }
}

class _CalendarHeatmap extends StatelessWidget {
  final DateTime selectedDate;
  final Map<int, int> dailyCounts;
  final void Function(int day) onDayTap;

  const _CalendarHeatmap({
    required this.selectedDate,
    required this.dailyCounts,
    required this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final daysInMonth = DateTime(selectedDate.year, selectedDate.month + 1, 0).day;
    final firstWeekday = DateTime(selectedDate.year, selectedDate.month, 1).weekday;
    final maxCount = dailyCounts.values.fold(0, (max, v) => v > max ? v : max);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                .map((d) => SizedBox(
                      width: 32,
                      child: Text(d,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurfaceVariant)),
                    ))
                .toList(),
          ),
          const SizedBox(height: 4),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
            ),
            itemCount: firstWeekday - 1 + daysInMonth,
            itemBuilder: (context, index) {
              final day = index - (firstWeekday - 1) + 1;
              if (day < 1 || day > daysInMonth) {
                return const SizedBox();
              }
              final count = dailyCounts[day] ?? 0;
              final opacity = maxCount > 0 ? (count / maxCount).clamp(0.0, 1.0) : 0.0;

              return GestureDetector(
                onTap: count > 0 ? () => onDayTap(day) : null,
                child: Container(
                  decoration: BoxDecoration(
                    color: count > 0
                        ? theme.colorScheme.primary.withValues(alpha: 0.2 + 0.8 * opacity)
                        : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Center(
                    child: Text(
                      '$day',
                      style: TextStyle(
                        fontSize: 12,
                        color: count > 0
                            ? theme.colorScheme.onPrimary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  final int day;
  final int month;
  final int year;
  final List<dynamic> photos;
  final VoidCallback onTap;

  const _DayCard({
    required this.day,
    required this.month,
    required this.year,
    required this.photos,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final weekday = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
        [DateTime(year, month, day).weekday - 1];

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SizedBox(
                width: 48,
                child: Column(
                  children: [
                    Text('$day',
                        style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold)),
                    Text(weekday,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 60,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: photos.length > 5 ? 5 : photos.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 4),
                    itemBuilder: (context, index) {
                      final photo = photos[index];
                      return PhotoThumbnail(
                        path: photo.localPath,
                        width: 60,
                        height: 60,
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text('${photos.length}',
                  style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary)),
            ],
          ),
        ),
      ),
    );
  }
}
