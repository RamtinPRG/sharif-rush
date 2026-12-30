import 'dart:math' as math;

import '../core/lane_movement.dart';

/// Difficulty and safety parameters in normalized screen-height units.
class DifficultySystem {
  static const double initialSpeed = 0.55;
  static const double acceleration = 0.006;
  static const double maximumSpeed = 0.90;

  static const double twoLaneChangeTime = 2 / LaneMovement.lanesPerSecond;
  static const double reactionMargin = 0.30;

  // The maximum combined vertical hitbox clearance is about 0.155 screen
  // heights. Round up and reserve extra room for component mounting timing.
  static const double verticalClearance = 0.19;

  // Even at maximum speed, a player has enough free travel time between
  // consecutive collision zones for two lane changes plus a reaction margin.
  static const double minimumRowDistance =
      maximumSpeed * (twoLaneChangeTime + reactionMargin) + verticalClearance;

  static double speedAt(double elapsedSeconds) {
    return math.min(initialSpeed + acceleration * elapsedSeconds, maximumSpeed);
  }
}
