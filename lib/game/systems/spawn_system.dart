import 'dart:math';

import '../core/item_types.dart';
import '../core/track_geometry.dart';
import 'difficulty_system.dart';

/// One row of hazards with a collectible on an unobstructed lane.
class SpawnPattern {
  SpawnPattern({
    required Map<int, ObstacleType> obstacles,
    required this.collectibleLane,
    required this.collectible,
    this.isShield = false,
  }) : obstacles = Map.unmodifiable(obstacles);

  final Map<int, ObstacleType> obstacles;
  final int collectibleLane;
  final CollectibleType collectible;
  final bool isShield;
}

/// Produces controlled random rows at a safe minimum spatial interval.
class SpawnSystem {
  SpawnSystem({Random? random}) : _random = random ?? Random();

  static const double firstSpawnDelay = 0.25;
  static const int shieldEveryRows = 5;

  final Random _random;
  double _remaining = firstSpawnDelay;
  double _distanceSinceRow = 0;
  bool _hasSpawned = false;
  int _rowCount = 0;

  SpawnPattern? advance(double dt, {required double speed}) {
    if (!_hasSpawned) {
      _remaining -= dt;
      if (_remaining > 0) return null;
      _hasSpawned = true;
    } else {
      _distanceSinceRow += speed * dt;
      if (_distanceSinceRow < DifficultySystem.minimumRowDistance) {
        return null;
      }
    }

    // Discard overshoot: never spawn overlapping rows after a long frame.
    _distanceSinceRow = 0;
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

    _rowCount++;
    return SpawnPattern(
      isShield: _rowCount % shieldEveryRows == 0,
      obstacles: obstacles,
      collectibleLane: freeLanes[_random.nextInt(freeLanes.length)],
      collectible: CollectibleType
          .values[_random.nextInt(CollectibleType.values.length)],
    );
  }
}
