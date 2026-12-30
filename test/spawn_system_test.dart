import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/game/core/item_types.dart';
import 'package:sharif_rush/game/core/track_geometry.dart';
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

  test('Spawning respects the initial delay and row interval', () {
    final spawner = SpawnSystem(random: Random(1));
    expect(spawner.advance(0.1), isNull);
    expect(spawner.advance(0.2), isNotNull);
    expect(spawner.advance(0.5), isNull);
    expect(spawner.advance(0.71), isNotNull);
  });

  test('A long frame does not cause a burst of overlapping rows', () {
    final spawner = SpawnSystem(random: Random(1));
    expect(spawner.advance(10), isNotNull);
    expect(spawner.advance(0), isNull);
  });

  test('Collectible values follow the assignment examples', () {
    expect(
      CollectibleType.values.map((type) => type.coinValue),
      orderedEquals([5, 10, 15, 20, 30, 50]),
    );
  });
}
