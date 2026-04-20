import 'dart:math';

class ChartScaleResult {
  final double minY;
  final double maxY;
  final double interval;

  ChartScaleResult({
    required this.minY,
    required this.maxY,
    required this.interval,
  });
}

class ChartScaleHelper {
  /// Calculates optimal minY, maxY, and interval for a chart based on data points.
  static ChartScaleResult calculateScale(List<double> data) {
    if (data.isEmpty) {
      return ChartScaleResult(minY: 0, maxY: 100, interval: 20);
    }

    double minVal = data.reduce(min);
    double maxVal = data.reduce(max);

    // 1. Handle single value or identical values
    if (minVal == maxVal) {
      if (minVal == 0) {
        return ChartScaleResult(minY: 0, maxY: 10, interval: 2);
      }
      // Add ±10% padding
      double padding = (minVal.abs() * 0.1).clamp(1.0, double.infinity);
      minVal -= padding;
      maxVal += padding;
    }

    // 2. Add professional padding (e.g., 15% extra space)
    double range = maxVal - minVal;
    minVal = minVal < 0 ? minVal - (range * 0.15) : min(0.0, minVal); // Keep 0 as baseline if all positive
    maxVal = maxVal + (range * 0.15);

    // 3. Calculate "Nice" Interval
    // Aim for ~5 intervals
    double rawInterval = (maxVal - minVal) / 5;
    double interval = _getNiceNumber(rawInterval, true);

    // 4. Snap minY and maxY to multiples of the interval for a clean look
    double finalMinY = (minVal / interval).floorToDouble() * interval;
    double finalMaxY = (maxVal / interval).ceilToDouble() * interval;

    // Ensure range is never zero
    if (finalMaxY <= finalMinY) {
      finalMaxY = finalMinY + interval;
    }

    return ChartScaleResult(
      minY: finalMinY,
      maxY: finalMaxY,
      interval: interval,
    );
  }

  /// Finds a "nice" number (1, 2, 5, 10, etc.) near the input value.
  static double _getNiceNumber(double range, bool round) {
    double exponent = (log(range) / ln10).floorToDouble();
    double fraction = range / pow(10, exponent);
    double niceFraction;

    if (round) {
      if (fraction < 1.5) {
        niceFraction = 1;
      } else if (fraction < 3) {
        niceFraction = 2;
      } else if (fraction < 7) {
        niceFraction = 5;
      } else {
        niceFraction = 10;
      }
    } else {
      if (fraction <= 1) {
        niceFraction = 1;
      } else if (fraction <= 2) {
        niceFraction = 2;
      } else if (fraction <= 5) {
        niceFraction = 5;
      } else {
        niceFraction = 10;
      }
    }

    return niceFraction * pow(10, exponent);
  }
}
