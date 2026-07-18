import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/photo_provider.dart';
import '../../widgets/stats_card.dart';
import '../../../core/utils/location_utils.dart';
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
                  _buildOverviewCards(analytics, ref, context),
                  const SizedBox(height: 20),
                  Text('Year Heatmap', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  HeatmapWidget(
                    analytics: analytics,
                  ),
                  const SizedBox(height: 20),
                  Text('Photo Trend', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 220,
                    child: TrendChart(
                      analytics: analytics,
                      selectedYear: ref.watch(selectedYearProvider),
                    ),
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

  Widget _buildOverviewCards(analytics, WidgetRef ref, BuildContext context) {
    final photosAsync = ref.watch(photosProvider);
    final allPhotos = photosAsync.valueOrNull ?? [];

    final cameras = <String, int>{};
    final topLocations = <String, int>{};
    int withLocation = 0;
    for (final p in allPhotos) {
      if (p.cameraModel != null && p.cameraModel!.isNotEmpty) {
        cameras[p.cameraModel!] = (cameras[p.cameraModel!] ?? 0) + 1;
      }
      if (p.latitude != null && p.longitude != null) {
        withLocation++;
        final key = locationLabel(p.latitude!, p.longitude!);
        topLocations[key] = (topLocations[key] ?? 0) + 1;
      }
    }
    final topCamera = cameras.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final topPlace = topLocations.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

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
                value: withLocation > 0 ? '${(withLocation / allPhotos.length * 100).toStringAsFixed(0)}%' : '0%',
                icon: Icons.map,
              ),
            ),
          ],
        ),
        if (topCamera.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Top Cameras', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: topCamera.take(3).map((e) => ListTile(
                leading: const Icon(Icons.camera_alt),
                title: Text(e.key),
                trailing: Text('${e.value}', style: const TextStyle(fontWeight: FontWeight.bold)),
              )).toList(),
            ),
          ),
        ],
        if (topPlace.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Top Locations', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: topPlace.take(3).map((e) => ListTile(
                leading: const Icon(Icons.location_on),
                title: Text(e.key),
                trailing: Text('${e.value} photos', style: const TextStyle(fontWeight: FontWeight.bold)),
              )).toList(),
            ),
          ),
        ],
      ],
    );
  }

  String _formatNumber(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return n.toString();
  }
}
