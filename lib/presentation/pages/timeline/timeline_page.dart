import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/photo_provider.dart';
import 'year_view.dart';
import 'month_view.dart';
import 'day_view.dart';

class TimelinePage extends ConsumerWidget {
  const TimelinePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewMode = ref.watch(timelineViewModeProvider);
    final selectedDate = ref.watch(selectedDateProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_titleForMode(viewMode, selectedDate)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(photosProvider.notifier).scanPhotos(),
            tooltip: 'Scan photos',
          ),
        ],
      ),
      body: _buildBody(context, ref, viewMode),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, TimelineViewMode mode) {
    switch (mode) {
      case TimelineViewMode.year:
        return const YearView();
      case TimelineViewMode.month:
        return const MonthView();
      case TimelineViewMode.day:
        return const DayView();
    }
  }

  String _titleForMode(TimelineViewMode mode, DateTime date) {
    switch (mode) {
      case TimelineViewMode.year: return 'Life Timeline';
      case TimelineViewMode.month:
        return '${_months[date.month - 1]} ${date.year}';
      case TimelineViewMode.day:
        return '${_months[date.month - 1]} ${date.day}, ${date.year}';
    }
  }
}

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];
