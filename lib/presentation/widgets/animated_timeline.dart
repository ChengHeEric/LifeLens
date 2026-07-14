import 'package:flutter/material.dart';
import '../../core/utils/color_utils.dart';
import '../../core/theme/app_theme.dart';

class AnimatedTimeline extends StatelessWidget {
  final int year;
  final int photoCount;
  final double height;

  const AnimatedTimeline({
    super.key,
    required this.year,
    required this.photoCount,
    this.height = 4,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(height / 2),
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segments = _generateMonthlyCounts();
          if (segments.isEmpty) return const SizedBox();

          final maxCount = segments.map((e) => e.count).reduce((a, b) => a > b ? a : b);
          final segmentWidth = constraints.maxWidth / 12;

          return Row(
            children: List.generate(12, (index) {
              final count = segments[index].count;
              final ratio = maxCount > 0 ? count / maxCount : 0.0;
              final fillHeight = ratio * height;

              return Container(
                width: segmentWidth - 1,
                margin: const EdgeInsets.symmetric(horizontal: 0.5),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (fillHeight > 0)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        width: segmentWidth - 1,
                        height: fillHeight.clamp(1.0, height),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(1),
                          gradient: LinearGradient(
                            colors: [
                              ColorUtils.gradientAtPosition(index / 12, AppTheme.timelineGradient),
                              ColorUtils.gradientAtPosition((index + 1) / 12, AppTheme.timelineGradient),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }),
          );
        },
      ),
    );
  }

  List<_MonthCount> _generateMonthlyCounts() {
    return List.generate(12, (i) => _MonthCount(month: i + 1, count: 0));
  }
}

class _MonthCount {
  final int month;
  final int count;
  const _MonthCount({required this.month, required this.count});
}
