import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/photo_provider.dart';
import 'year_view.dart';
import 'month_view.dart';
import 'week_view.dart';
import 'day_view.dart';

class TimelinePage extends ConsumerWidget {
  const TimelinePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewMode = ref.watch(timelineViewModeProvider);
    final selectedDate = ref.watch(selectedDateProvider);

    return PopScope(
      canPop: viewMode == TimelineViewMode.year,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          if (viewMode == TimelineViewMode.day) {
            ref.read(timelineViewModeProvider.notifier).state = TimelineViewMode.week;
          } else if (viewMode == TimelineViewMode.week) {
            ref.read(timelineViewModeProvider.notifier).state = TimelineViewMode.month;
          } else if (viewMode == TimelineViewMode.month) {
            ref.read(timelineViewModeProvider.notifier).state = TimelineViewMode.year;
          }
        }
      },
      child: Scaffold(
      appBar: AppBar(
        leading: viewMode != TimelineViewMode.year
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  if (viewMode == TimelineViewMode.day) {
                    ref.read(timelineViewModeProvider.notifier).state = TimelineViewMode.week;
                  } else if (viewMode == TimelineViewMode.week) {
                    ref.read(timelineViewModeProvider.notifier).state = TimelineViewMode.month;
                  } else if (viewMode == TimelineViewMode.month) {
                    ref.read(timelineViewModeProvider.notifier).state = TimelineViewMode.year;
                  }
                },
              )
            : null,
        title: viewMode == TimelineViewMode.month || viewMode == TimelineViewMode.week
            ? FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () {
                        final d = viewMode == TimelineViewMode.month
                            ? DateTime(selectedDate.year, selectedDate.month - 1, 1)
                            : selectedDate.subtract(const Duration(days: 7));
                        ref.read(selectedDateProvider.notifier).state = d;
                      },
                    ),
                    Text(_titleForMode(viewMode, selectedDate)),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () {
                        final d = viewMode == TimelineViewMode.month
                            ? DateTime(selectedDate.year, selectedDate.month + 1, 1)
                            : selectedDate.add(const Duration(days: 7));
                        ref.read(selectedDateProvider.notifier).state = d;
                      },
                    ),
                  ],
                ),
              )
            : Text(_titleForMode(viewMode, selectedDate)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(photosProvider.notifier).scanPhotos(),
            tooltip: 'Scan photos',
          ),
        ],
      ),
      body: _buildBody(context, ref, viewMode),
    ),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, TimelineViewMode mode) {
    switch (mode) {
      case TimelineViewMode.year:
        return const YearView();
      case TimelineViewMode.month:
        return const MonthView();
      case TimelineViewMode.week:
        return const WeekView();
      case TimelineViewMode.day:
        return const DayView();
    }
  }

  String _titleForMode(TimelineViewMode mode, DateTime date) {
    switch (mode) {
      case TimelineViewMode.year: return 'Life Timeline';
      case TimelineViewMode.month:
        return '${_months[date.month - 1]} ${date.year}';
      case TimelineViewMode.week: {
        final start = _weekStart(date);
        final end = start.add(const Duration(days: 6));
        return '${start.month}/${start.day} - ${end.month}/${end.day}';
      }
      case TimelineViewMode.day:
        return '${_months[date.month - 1]} ${date.day}, ${date.year}';
    }
  }

  DateTime _weekStart(DateTime date) {
    final diff = date.weekday - 1;
    return DateTime(date.year, date.month, date.day - diff);
  }
}

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];
