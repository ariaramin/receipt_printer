import 'package:flutter/animation.dart';

/// Piecewise-linear feed with dwell intervals, specified by observed stages.
class FeedCurve extends Curve {
  const FeedCurve();
  @override
  double transformInternal(double t) {
    const points = <(double, double)>[
      (0, 0),
      (.11, 14 / 96),
      (.16, 14 / 96),
      (.27, 29 / 96),
      (.32, 29 / 96),
      (.45, 47 / 96),
      (.50, 47 / 96),
      (.64, 67 / 96),
      (.69, 67 / 96),
      (.84, 84 / 96),
      (1, 1),
    ];
    for (var i = 1; i < points.length; i++) {
      final (endTime, endValue) = points[i];
      if (t <= endTime) {
        final (startTime, startValue) = points[i - 1];
        return startValue +
            (endValue - startValue) * (t - startTime) / (endTime - startTime);
      }
    }
    return 1;
  }
}
