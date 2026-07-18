import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../data/models/analytics_model.dart';

class TimeDistributionChart extends StatelessWidget {
  final PhotoAnalytics analytics;

  const TimeDistributionChart({super.key, required this.analytics});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = analytics.hourlyDistribution;

    if (data.isEmpty) {
      return Center(
        child: Text('No time data available', style: theme.textTheme.bodyMedium),
      );
    }

    final maxY = data.map((e) => e.count).reduce((a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('When You Take Photos', style: theme.textTheme.titleSmall),
            const SizedBox(height: 16),
            Expanded(
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: (maxY * 1.2).ceilToDouble(),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        return BarTooltipItem(
                          '$groupIndex:00 - ${groupIndex + 1}:00\n${rod.toY.toInt()} photos',
                          TextStyle(
                            color: theme.colorScheme.onInverseSurface,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final hour = value.toInt();
                          if (hour < 0 || hour > 23) return const SizedBox();
                          if (hour % 3 != 0) return const SizedBox();
                          final label = '${hour.toString().padLeft(2, '0')}:00';
                          return SideTitleWidget(
                            meta: meta,
                            child: Text(label, style: const TextStyle(fontSize: 8)),
                          );
                        },
                        reservedSize: 24,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: const TextStyle(fontSize: 9),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(24, (index) {
                    final count = data.where((d) => d.hour == index).fold<int>(0, (sum, d) => sum + d.count);
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: count.toDouble(),
                          color: _hourColor(index),
                          width: 8,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(3),
                            topRight: Radius.circular(3),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _hourColor(int hour) {
    if (hour < 6) return const Color(0xFF1A1A2E);
    if (hour < 10) return const Color(0xFFFFB347);
    if (hour < 14) return const Color(0xFF4CAF50);
    if (hour < 18) return const Color(0xFF6C63FF);
    if (hour < 22) return const Color(0xFFFF6584);
    return const Color(0xFF1A1A2E);
  }
}
