import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/game.dart';

import 'components/collectible_component.dart';
import 'components/obstacle_component.dart';
import 'components/player_component.dart';
import 'components/scrolling_entity.dart';
import 'components/track_component.dart';
import 'core/lane_movement.dart';
import 'core/run_session.dart';
import 'core/world_motion.dart';
import 'systems/collision_system.dart';
import 'systems/spawn_system.dart';

/// The root of the Flame component tree and the game's update/render loop.
class SharifRushGame extends FlameGame {
  SharifRushGame() {
    // Application lifecycle is owned by GameFlowController and the Flutter
    // observer. Do not let Flame independently auto-resume on foreground.
    pauseWhenBackgrounded = false;
  }

  final LaneMovement movement = LaneMovement();
  final WorldMotion motion = WorldMotion();
  final SpawnSystem spawnSystem = SpawnSystem();
  final RunSession session = RunSession();
  final CollisionSystem collisionSystem = CollisionSystem();
  late final PlayerComponent player = PlayerComponent(movement, session);
  bool _runActive = true;

  bool get isRunActive => _runActive;

  void pauseRun() {
    _runActive = false;
    pauseEngine();
  }

  void resumeRun() {
    if (session.isGameOver) return;
    _runActive = true;
    resumeEngine();
  }

  @override
  Color backgroundColor() => const Color(0xFF202C34);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await addAll([TrackComponent(motion), player]);
  }

  @override
  void update(double dt) {
    if (!_runActive || session.isGameOver) return;

    // Smaller simulation steps reduce tunneling during slow frames.
    // Limit catch-up to avoid a giant jump after a long application stall.
    var remaining = math.min(dt, 0.25);
    if (remaining <= 0) {
      super.update(0);
      return;
    }

    while (remaining > 0 && !session.isGameOver) {
      final step = math.min(remaining, 1 / 60);
      _updateStep(step);
      remaining -= step;
    }
  }

  void _updateStep(double dt) {
    // Every moving component, the score, and the spawner use the same
    // starting speed for this simulation substep.
    final stepSpeed = motion.speed;
    session.advance(dt, distanceDelta: stepSpeed * dt);
    super.update(dt);
    motion.advance(dt);

    if (player.isMounted) {
      collisionSystem.resolve(
        player: player,
        entities: children.whereType<ScrollingEntity>(),
        session: session,
      );
    }

    if (session.isGameOver) {
      pauseRun();
      return;
    }

    final pattern = spawnSystem.advance(dt, speed: stepSpeed);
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

  void moveLeft() {
    if (_runActive && !session.isGameOver) movement.moveBy(-1);
  }

  void moveRight() {
    if (_runActive && !session.isGameOver) movement.moveBy(1);
  }
}
