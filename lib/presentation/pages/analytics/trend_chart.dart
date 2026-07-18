import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../data/models/analytics_model.dart';

class TrendChart extends StatelessWidget {
  final PhotoAnalytics analytics;
  final int? selectedYear;

  const TrendChart({super.key, required this.analytics, this.selectedYear});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final monthlyData = _aggregateMonthly(analytics.dailyCounts);
    final year = selectedYear ?? (monthlyData.isNotEmpty ? monthlyData.last.year : null);
    final filtered = year != null
        ? monthlyData.where((m) => m.year == year).toList()
        : monthlyData;

    if (monthlyData.isEmpty) {
      return Center(
        child: Text('No trend data available', style: theme.textTheme.bodyMedium),
      );
    }

    final maxY = filtered.isEmpty ? 1 : filtered.map((e) => e.count).reduce((a, b) => a > b ? a : b);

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
                        final item = filtered[groupIndex];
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
                        interval: 3,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= filtered.length) return const SizedBox();
                          if (idx % 3 != 0 && idx % 12 != 0) return const SizedBox();
                          final label = filtered[idx].label;
                          return SideTitleWidget(
                            meta: meta,
                            child: Text(
                              label,
                              style: const TextStyle(fontSize: 8),
                            ),
                          );
                        },
                        reservedSize: 32,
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
                  barGroups: List.generate(filtered.length, (index) {
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: filtered[index].count.toDouble(),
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
      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      const names = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      final label = month == 1 ? '${names[month - 1]} $year' : names[month - 1];
      return _MonthData(label, year, monthly[k] ?? 0);
    }).toList();
  }
}

class _MonthData {
  final String label;
  final int year;
  final int count;
  const _MonthData(this.label, this.year, this.count);
}
