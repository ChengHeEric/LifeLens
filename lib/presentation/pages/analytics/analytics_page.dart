import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/photo_provider.dart';
import '../../widgets/stats_card.dart';
import 'heatmap_widget.dart';
import 'trend_chart.dart';
import 'time_distribution_chart.dart';

class AnalyticsPage extends ConsumerWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analytics = ref.watch(analyticsProvider);
    final photosAsync = ref.watch(photosProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: photosAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (_) {
          if (analytics == null) {
            return const Center(child: Text('No data available'));
          }
          return RefreshIndicator(
            onRefresh: () => ref.read(photosProvider.notifier).scanPhotos(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOverviewCards(analytics),
                  const SizedBox(height: 20),
                  Text('Year Heatmap', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 160,
                    child: HeatmapWidget(
                      analytics: analytics,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Photo Trend', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 220,
                    child: TrendChart(analytics: analytics),
                  ),
                  const SizedBox(height: 20),
                  Text('Time of Day', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 220,
                    child: TimeDistributionChart(analytics: analytics),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOverviewCards(analytics) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: StatsCard(
                title: 'Total Photos',
                value: _formatNumber(analytics.totalPhotos),
                icon: Icons.photo_library,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatsCard(
                title: 'Screenshots',
                value: '${(analytics.screenshotRatio * 100).toStringAsFixed(0)}%',
                icon: Icons.crop_original,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: StatsCard(
                title: 'Days w/ Photos',
                value: '${analytics.daysWithPhotos}',
                icon: Icons.calendar_today,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatsCard(
                title: 'Longest Streak',
                value: '${analytics.longestStreak} days',
                icon: Icons.local_fire_department,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: StatsCard(
                title: 'Avg/Day',
                value: analytics.averagePhotosPerDay.toStringAsFixed(1),
                icon: Icons.trending_up,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatsCard(
                title: 'With Location',
                value: '${(analytics.locationRatio * 100).toStringAsFixed(0)}%',
                icon: Icons.map,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatNumber(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return n.toString();
  }
}
