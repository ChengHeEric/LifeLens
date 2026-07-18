import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:lifelens/core/utils/color_utils.dart';

void main() {
  group('ColorUtils', () {
    test('heatmapColor returns dark for zero count', () {
      final color = ColorUtils.heatmapColor(0, 100);
      expect(color, const Color(0xFF1A1A2E));
    });

    test('heatmapColor returns darkest for maxCount 0', () {
      final color = ColorUtils.heatmapColor(10, 0);
      expect(color, const Color(0xFF1A1A2E));
    });

    test('heatmapColor returns brighter for higher ratios', () {
      final low = ColorUtils.heatmapColor(1, 100);
      final high = ColorUtils.heatmapColor(90, 100);
      expect(high, isNot(low));
    });

    test('gradientAtPosition returns first color at position 0', () {
      final colors = [Colors.red, Colors.blue, Colors.green];
      expect(ColorUtils.gradientAtPosition(0, colors), Colors.red);
    });

    test('gradientAtPosition returns last color at position 1', () {
      final colors = [Colors.red, Colors.blue, Colors.green];
      expect(ColorUtils.gradientAtPosition(1, colors), Colors.green);
    });

    test('gradientAtPosition returns mid color at position 0.5', () {
      final colors = [Colors.red, Colors.blue, Colors.green];
      final mid = ColorUtils.gradientAtPosition(0.5, colors);
      expect(mid, isNot(Colors.red));
      expect(mid, isNot(Colors.green));
    });

    test('gradientAtPosition returns grey for empty colors', () {
      expect(ColorUtils.gradientAtPosition(0.5, []), Colors.grey);
    });

    test('timeOfDayColor returns different colors for different hours', () {
      final morning = ColorUtils.timeOfDayColor(DateTime(2024, 1, 1, 8, 0));
      final night = ColorUtils.timeOfDayColor(DateTime(2024, 1, 1, 2, 0));
      expect(morning, isNot(night));
    });
  });
}
