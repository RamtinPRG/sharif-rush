import 'dart:math';

import '../core/item_types.dart';
import '../core/track_geometry.dart';

/// One row of hazards with a collectible on an unobstructed lane.
class SpawnPattern {
  SpawnPattern({
    required Map<int, ObstacleType> obstacles,
    required this.collectibleLane,
    required this.collectible,
  }) : obstacles = Map.unmodifiable(obstacles);

  final Map<int, ObstacleType> obstacles;
  final int collectibleLane;
  final CollectibleType collectible;
}

/// Produces controlled random rows at a fixed time interval.
class SpawnSystem {
  SpawnSystem({Random? random}) : _random = random ?? Random();

  static const double firstSpawnDelay = 0.25;
  static const double rowInterval = 1.2;

  final Random _random;
  double _remaining = firstSpawnDelay;

  SpawnPattern? advance(double dt) {
    _remaining -= dt;
    if (_remaining > 0) return null;

    // Avoid spawning a burst of overlapping rows after a long frame.
    _remaining = rowInterval;
    return nextPattern();
  }

  SpawnPattern nextPattern() {
    // All nonempty three-bit masks except 111 are valid.
    final mask = 1 + _random.nextInt(6);
    final obstacles = <int, ObstacleType>{};
    final freeLanes = <int>[];

    for (var lane = 0; lane < TrackGeometry.laneCount; lane++) {
      if ((mask & (1 << lane)) != 0) {
        obstacles[lane] =
            ObstacleType.values[_random.nextInt(ObstacleType.values.length)];
      } else {
        freeLanes.add(lane);
      }
    }

    return SpawnPattern(
      obstacles: obstacles,
      collectibleLane: freeLanes[_random.nextInt(freeLanes.length)],
      collectible: CollectibleType
          .values[_random.nextInt(CollectibleType.values.length)],
    );
  }
}
