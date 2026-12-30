import 'dart:math' as math;

import 'track_geometry.dart';

/// Lane movement is independent of screen dimensions and Flame rendering.
class LaneMovement {
  static const double lanesPerSecond = 5;

  int _targetLane = 1;
  double _lanePosition = 1;

  int get targetLane => _targetLane;
  double get lanePosition => _lanePosition;

  void moveBy(int direction) {
    _targetLane = (_targetLane + direction)
        .clamp(0, TrackGeometry.laneCount - 1)
        .toInt();
  }

  /// Move towards the target without overshooting, even with a large dt.
  void update(double dt) {
    final target = _targetLane.toDouble();
    final step = lanesPerSecond * dt;
    if (_lanePosition < target) {
      _lanePosition = math.min(_lanePosition + step, target);
    } else if (_lanePosition > target) {
      _lanePosition = math.max(_lanePosition - step, target);
    }
  }
}
