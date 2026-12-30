import 'dart:ui';

import 'package:flame/game.dart';

import 'components/collectible_component.dart';
import 'components/obstacle_component.dart';
import 'components/player_component.dart';
import 'components/track_component.dart';
import 'core/lane_movement.dart';
import 'core/world_motion.dart';
import 'systems/spawn_system.dart';

/// The root of the Flame component tree and the game's update/render loop.
class SharifRushGame extends FlameGame {
  final LaneMovement movement = LaneMovement();
  final WorldMotion motion = WorldMotion();
  final SpawnSystem spawnSystem = SpawnSystem();

  @override
  Color backgroundColor() => const Color(0xFF202C34);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await addAll([TrackComponent(motion), PlayerComponent(movement)]);
  }

  @override
  void update(double dt) {
    super.update(dt);

    final pattern = spawnSystem.advance(dt);
    if (pattern == null) return;

    addAll([
      for (final entry in pattern.obstacles.entries)
        ObstacleComponent(lane: entry.key, motion: motion, type: entry.value),
      CollectibleComponent(
        lane: pattern.collectibleLane,
        motion: motion,
        type: pattern.collectible,
      ),
    ]);
  }

  void moveLeft() => movement.moveBy(-1);

  void moveRight() => movement.moveBy(1);
}
