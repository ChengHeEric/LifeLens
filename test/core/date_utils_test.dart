import 'package:flutter_test/flutter_test.dart';
import 'package:lifelens/core/utils/date_utils.dart' as du;

void main() {
  group('DateFormatUtil', () {
    final date = DateTime(2024, 6, 15, 14, 30, 0);

    test('year returns correct format', () {
      expect(du.DateFormatUtil.year(date), '2024');
    });

    test('month returns correct format', () {
      expect(du.DateFormatUtil.month(date), contains('Jun'));
      expect(du.DateFormatUtil.month(date), contains('2024'));
    });

    test('day returns correct format', () {
      expect(du.DateFormatUtil.day(date), contains('15'));
      expect(du.DateFormatUtil.day(date), contains('2024'));
    });

    test('time returns HH:mm', () {
      expect(du.DateFormatUtil.time(date), '14:30');
    });

    test('isSameDay returns true for same day', () {
      final a = DateTime(2024, 1, 1, 10, 0);
      final b = DateTime(2024, 1, 1, 22, 0);
      expect(du.DateFormatUtil.isSameDay(a, b), true);
    });

    test('isSameDay returns false for different days', () {
      expect(du.DateFormatUtil.isSameDay(
        DateTime(2024, 1, 1), DateTime(2024, 1, 2)), false);
    });

    test('isSameMonth returns true for same month', () {
      expect(du.DateFormatUtil.isSameMonth(
        DateTime(2024, 3, 1), DateTime(2024, 3, 31)), true);
    });

    test('daysBetween returns correct difference', () {
      expect(du.DateFormatUtil.daysBetween(
        DateTime(2024, 1, 1), DateTime(2024, 1, 10)), 9);
    });

    test('hoursBetween returns correct difference', () {
      expect(du.DateFormatUtil.hoursBetween(
        DateTime(2024, 1, 1, 8, 0), DateTime(2024, 1, 1, 14, 0)), 6);
    });

    test('startOfDay returns midnight', () {
      final result = du.DateFormatUtil.startOfDay(DateTime(2024, 6, 15, 14, 30));
      expect(result.hour, 0);
      expect(result.minute, 0);
      expect(result.second, 0);
    });

    test('startOfMonth returns first day', () {
      final result = du.DateFormatUtil.startOfMonth(DateTime(2024, 6, 15));
      expect(result.day, 1);
    });

    test('startOfYear returns Jan 1', () {
      final result = du.DateFormatUtil.startOfYear(DateTime(2024, 6, 15));
      expect(result.month, 1);
      expect(result.day, 1);
    });
  });
}
