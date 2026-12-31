import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/game.dart';

import '../services/game_audio.dart';
import 'art/campus_art.dart';
import 'components/chaser_component.dart';
import 'components/collectible_component.dart';
import 'components/feedback_burst.dart';
import 'components/obstacle_component.dart';
import 'components/player_component.dart';
import 'components/scrolling_entity.dart';
import 'components/shield_component.dart';
import 'components/track_component.dart';
import 'core/jump_motion.dart';
import 'core/lane_movement.dart';
import 'core/run_session.dart';
import 'core/runner_character.dart';
import 'core/world_motion.dart';
import 'systems/collision_system.dart';
import 'systems/spawn_system.dart';

/// The root of the Flame component tree and the game's update/render loop.
class SharifRushGame extends FlameGame {
  SharifRushGame({this.character = RunnerCharacter.student}) {
    // Application lifecycle is owned by GameFlowController and the Flutter
    // observer. Do not let Flame independently auto-resume on foreground.
    pauseWhenBackgrounded = false;
  }

  final RunnerCharacter character;
  final LaneMovement movement = LaneMovement();
  final JumpMotion jump = JumpMotion();
  final WorldMotion motion = WorldMotion();
  final SpawnSystem spawnSystem = SpawnSystem();
  final RunSession session = RunSession();
  final CollisionSystem collisionSystem = CollisionSystem();
  late final CampusArt art;
  late final PlayerComponent player;
  bool _runActive = true;

  bool get isRunActive => _runActive;

  void pauseRun() {
    _runActive = false;
    pauseEngine();
    unawaited(GameAudio.stopAll());
  }

  void resumeRun() {
    if (session.isGameOver) return;
    _runActive = true;
    resumeEngine();
  }

  @override
  Color backgroundColor() => const Color(0xFF4F6136);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    art = await CampusArt.load(
      (path) => images.load(path),
      character: character,
    );
    player = PlayerComponent(
      movement,
      session,
      jump: jump,
      frames: art.runnerFrames,
    );
    await addAll([
      TrackComponent(motion, art.groundTexture),
      player,
      ChaserComponent(
        movement: movement,
        jump: jump,
        session: session,
        frames: art.chaserFrames,
      ),
    ]);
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
    jump.update(dt);
    super.update(dt);
    motion.advance(dt);

    if (player.isMounted) {
      collisionSystem.resolve(
        player: player,
        entities: children.whereType<ScrollingEntity>(),
        session: session,
        onEvent: _onCollisionEvent,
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
        ObstacleComponent(
          lane: entry.key,
          motion: motion,
          type: entry.value,
          sprite: art.obstacle(entry.value),
        ),
      if (pattern.isShield)
        ShieldComponent(lane: pattern.collectibleLane, motion: motion)
      else
        CollectibleComponent(
          lane: pattern.collectibleLane,
          motion: motion,
          type: pattern.collectible,
          sprite: art.collectible(pattern.collectible),
        ),
    ]);
  }

  void _onCollisionEvent(CollisionEvent event) {
    add(FeedbackBurst(event, math.max(12.0, player.size.x * 0.75)));
    unawaited(GameAudio.play(event.kind));
  }

  void jumpUp() {
    if (_runActive && !session.isGameOver) jump.tryJump();
  }

  void moveLeft() {
    if (_runActive && !session.isGameOver) movement.moveBy(-1);
  }

  void moveRight() {
    if (_runActive && !session.isGameOver) movement.moveBy(1);
  }
}
