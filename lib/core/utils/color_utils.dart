import 'package:flutter/material.dart';

class ColorUtils {
  ColorUtils._();

  static Color heatmapColor(int count, int maxCount) {
    if (maxCount == 0 || count == 0) return const Color(0xFF1A1A2E);
    final ratio = count / maxCount;
    if (ratio < 0.25) return const Color(0xFF16213E);
    if (ratio < 0.5) return const Color(0xFF0F3460);
    if (ratio < 0.75) return const Color(0xFF533483);
    return const Color(0xFFE94560);
  }

  static Color gradientAtPosition(double position, List<Color> colors) {
    if (colors.isEmpty) return Colors.grey;
    if (position <= 0) return colors.first;
    if (position >= 1) return colors.last;
    final segment = (colors.length - 1) * position;
    final index = segment.floor();
    final t = segment - index;
    if (index >= colors.length - 1) return colors.last;
    return Color.lerp(colors[index], colors[index + 1], t)!;
  }

  static Color timeOfDayColor(DateTime time) {
    final hour = time.hour;
    if (hour < 6) return const Color(0xFF1A1A2E);
    if (hour < 10) return const Color(0xFFFFB347);
    if (hour < 14) return const Color(0xFF4CAF50);
    if (hour < 18) return const Color(0xFF6C63FF);
    if (hour < 22) return const Color(0xFFFF6584);
    return const Color(0xFF1A1A2E);
  }

  static Color luminanceToColor(double luminance) {
    final clamped = luminance.clamp(0.0, 1.0);
    return HSLColor.fromAHSL(1.0, 260 * (1 - clamped), 0.6, 0.3 + 0.4 * clamped).toColor();
  }
}
