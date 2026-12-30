import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/game/core/item_types.dart';
import 'package:sharif_rush/game/core/track_geometry.dart';
import 'package:sharif_rush/game/core/world_motion.dart';
import 'package:sharif_rush/game/systems/difficulty_system.dart';
import 'package:sharif_rush/game/systems/spawn_system.dart';

void main() {
  test('Every generated row leaves an open lane for its collectible', () {
    final spawner = SpawnSystem(random: Random(42));

    for (var i = 0; i < 1000; i++) {
      final pattern = spawner.nextPattern();
      expect(pattern.obstacles.length, inInclusiveRange(1, 2));
      expect(
        pattern.obstacles.keys,
        everyElement(inInclusiveRange(0, TrackGeometry.laneCount - 1)),
      );
      expect(
        pattern.collectibleLane,
        inInclusiveRange(0, TrackGeometry.laneCount - 1),
      );
      expect(pattern.obstacles.containsKey(pattern.collectibleLane), isFalse);
    }
  });

  test('All six valid obstacle masks are available', () {
    final spawner = SpawnSystem(random: Random(42));
    final masks = <int>{};

    for (var i = 0; i < 1000; i++) {
      final pattern = spawner.nextPattern();
      masks.add(
        pattern.obstacles.keys.fold(0, (mask, lane) => mask | (1 << lane)),
      );
    }
    expect(masks, {1, 2, 3, 4, 5, 6});
  });

  test('Spawning respects the initial delay and spatial interval', () {
    final spawner = SpawnSystem(random: Random(1));
    const speed = DifficultySystem.initialSpeed;
    expect(spawner.advance(0.1, speed: speed), isNull);
    expect(spawner.advance(0.2, speed: speed), isNotNull);
    expect(spawner.advance(0.5, speed: speed), isNull);
    expect(spawner.advance(1.0, speed: speed), isNotNull);
  });

  test('Maximum speed never produces rows closer than the safety gap', () {
    final spawner = SpawnSystem(random: Random(1));
    const speed = DifficultySystem.maximumSpeed;
    final interval = DifficultySystem.minimumRowDistance / speed;
    expect(spawner.advance(0.3, speed: speed), isNotNull);
    expect(spawner.advance(interval - 0.01, speed: speed), isNull);
    expect(spawner.advance(0.02, speed: speed), isNotNull);
  });

  test('A long frame does not cause a burst of overlapping rows', () {
    final spawner = SpawnSystem(random: Random(1));
    expect(spawner.advance(10, speed: 0.55), isNotNull);
    expect(spawner.advance(0, speed: 0.55), isNull);
  });

  test('Two minutes of accelerating spawns preserve all safety rules', () {
    final spawner = SpawnSystem(random: Random(17));
    final motion = WorldMotion();
    const dt = 1 / 60;
    double distance = 0;
    double? previousRow;
    var rows = 0;

    for (var frame = 0; frame < 120 * 60; frame++) {
      final speed = motion.speed;
      expect(speed, lessThanOrEqualTo(DifficultySystem.maximumSpeed));
      distance += speed * dt;
      motion.advance(dt);
      final pattern = spawner.advance(dt, speed: speed);
      if (pattern == null) continue;

      rows++;
      expect(pattern.obstacles.length, inInclusiveRange(1, 2));
      expect(pattern.obstacles.containsKey(pattern.collectibleLane), isFalse);
      expect(pattern.isShield, rows % SpawnSystem.shieldEveryRows == 0);
      if (previousRow != null) {
        final gap = distance - previousRow;
        expect(
          gap + 1e-9,
          greaterThanOrEqualTo(DifficultySystem.minimumRowDistance),
        );
        final safeTime =
            (gap - DifficultySystem.verticalClearance) /
            DifficultySystem.maximumSpeed;
        expect(
          safeTime + 1e-9,
          greaterThanOrEqualTo(
            DifficultySystem.twoLaneChangeTime +
                DifficultySystem.reactionMargin,
          ),
        );
      }
      previousRow = distance;
    }
    expect(rows, greaterThan(90));
    expect(motion.speed, DifficultySystem.maximumSpeed);
  });

  test('Collectible values follow the assignment examples', () {
    expect(
      CollectibleType.values.map((type) => type.coinValue),
      orderedEquals([5, 10, 15, 20, 30, 50]),
    );
  });
}
