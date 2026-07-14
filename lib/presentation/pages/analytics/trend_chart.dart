import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../data/models/analytics_model.dart';

class TrendChart extends StatelessWidget {
  final PhotoAnalytics analytics;

  const TrendChart({super.key, required this.analytics});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final monthlyData = _aggregateMonthly(analytics.dailyCounts);

    if (monthlyData.isEmpty) {
      return Center(
        child: Text('No trend data available', style: theme.textTheme.bodyMedium),
      );
    }

    final maxY = monthlyData.map((e) => e.count).reduce((a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Monthly Photo Count', style: theme.textTheme.titleSmall),
            const SizedBox(height: 16),
            Expanded(
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: (maxY * 1.3).ceilToDouble(),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final item = monthlyData[groupIndex];
                        return BarTooltipItem(
                          '${item.label}\n${item.count} photos',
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
                          final idx = value.toInt();
                          if (idx < 0 || idx >= monthlyData.length) return const SizedBox();
                          final label = monthlyData[idx].label;
                          return SideTitleWidget(
                            meta: meta,
                            child: Text(
                              label,
                              style: const TextStyle(fontSize: 9),
                            ),
                          );
                        },
                        reservedSize: 28,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(monthlyData.length, (index) {
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: monthlyData[index].count.toDouble(),
                          color: theme.colorScheme.primary,
                          width: 12,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(4),
                            topRight: Radius.circular(4),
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

  List<_MonthData> _aggregateMonthly(List<DailyPhotoCount> dailyCounts) {
    final monthly = <String, int>{};
    for (final d in dailyCounts) {
      final dt = d.date;
      final key = '${dt.year}-${dt.month.toString().padLeft(2, '0')}';
      monthly[key] = (monthly[key] ?? 0) + d.count;
    }

    final sortedKeys = monthly.keys.toList()..sort();
    return sortedKeys.map((k) {
      final parts = k.split('-');
      final month = int.parse(parts[1]);
      const names = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
      return _MonthData(names[month - 1], monthly[k] ?? 0);
    }).toList();
  }
}

class _MonthData {
  final String label;
  final int count;
  const _MonthData(this.label, this.count);
}
