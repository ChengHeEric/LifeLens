import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/analytics_model.dart';
import '../../../core/utils/color_utils.dart';

class HeatmapWidget extends ConsumerWidget {
  final PhotoAnalytics analytics;

  const HeatmapWidget({super.key, required this.analytics});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dailyCounts = analytics.dailyCounts;
    if (dailyCounts.isEmpty) {
      return const Center(child: Text('No data'));
    }

    final theme = Theme.of(context);
    final maxCount = dailyCounts.fold<int>(0, (max, d) => d.count > max ? d.count : max);
    final years = dailyCounts.map((d) => d.date.year).toSet().toList()..sort();

    if (years.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: years.length,
            itemBuilder: (context, index) {
              final year = years[index];
              return _YearHeatmapRow(
                year: year,
                dailyCounts: dailyCounts,
                maxCount: maxCount,
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text('Less', style: theme.textTheme.bodySmall),
            const SizedBox(width: 4),
            ...List.generate(5, (i) => Container(
              width: 12,
              height: 12,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                color: ColorUtils.heatmapColor(
                    i * (maxCount ~/ 4), maxCount),
                borderRadius: BorderRadius.circular(2),
              ),
            )),
            const SizedBox(width: 4),
            Text('More', style: theme.textTheme.bodySmall),
          ],
        ),
      ],
    );
  }
}

class _YearHeatmapRow extends StatelessWidget {
  final int year;
  final List<DailyPhotoCount> dailyCounts;
  final int maxCount;

  const _YearHeatmapRow({
    required this.year,
    required this.dailyCounts,
    required this.maxCount,
  });

  @override
  Widget build(BuildContext context) {
    final yearDays = dailyCounts.where((d) => d.date.year == year).toList();
    final totalWeeks = 53;
    final weekData = <int, Map<int, int>>{};

    for (final day in yearDays) {
      final weekNum = _weekNumber(day.date);
      final weekday = day.date.weekday;
      weekData.putIfAbsent(weekNum, () => {});
      weekData[weekNum]![weekday] = day.count;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$year', style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
          )),
          const SizedBox(height: 4),
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: totalWeeks,
              itemBuilder: (context, weekIdx) {
                return Column(
                  children: List.generate(7, (dayIdx) {
                    final weekday = dayIdx + 1;
                    final count = weekData[weekIdx + 1]?[weekday] ?? 0;
                    return Container(
                      width: 10,
                      height: 10,
                      margin: const EdgeInsets.all(1),
                      decoration: BoxDecoration(
                        color: ColorUtils.heatmapColor(count, maxCount),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  int _weekNumber(DateTime date) {
    final firstDayOfYear = DateTime(date.year, 1, 1);
    final days = date.difference(firstDayOfYear).inDays;
    return ((days - firstDayOfYear.weekday + 10) / 7).floor() + 1;
  }
}
