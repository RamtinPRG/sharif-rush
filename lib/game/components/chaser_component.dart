import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../art/campus_art.dart';
import '../core/jump_motion.dart';
import '../core/lane_movement.dart';
import '../core/run_session.dart';
import '../core/track_geometry.dart';

/// Decorative pursuer: no additional collisions or AI are required.
class ChaserComponent extends PositionComponent {
  ChaserComponent({
    required this.movement,
    required this.jump,
    required this.session,
    required this.frames,
  }) : super(anchor: Anchor.center, priority: 2);

  final LaneMovement movement;
  final JumpMotion jump;
  final RunSession session;
  final List<Sprite> frames;
  TrackGeometry _track = const TrackGeometry(0, 0);
  double _lane = 1;
  double _runTime = 0.15;
  double _normalizedY = 0.93;

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _track = TrackGeometry(size.x, size.y);
    final width = math.min(_track.laneWidth * 0.55, size.y * 0.076);
    this.size.setValues(width, width * 1.15);
    _syncPosition();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _runTime += dt;
    // Follow the runner with a little delay rather than snapping lanes.
    final blend = math.min(1.0, dt * 5);
    _lane += (movement.lanePosition - _lane) * blend;

    // Losing lives makes the chaser visibly approach the runner.
    final targetY = 0.93 - (RunSession.initialLives - session.lives) * 0.028;
    _normalizedY += (targetY - _normalizedY) * blend;
    _syncPosition();
  }

  void _syncPosition() {
    position.setValues(_track.laneCenter(_lane), _normalizedY * _track.height);
  }

  @override
  void render(Canvas canvas) {
    drawRunningSprite(
      canvas,
      frames,
      Rect.fromCenter(
        center: Offset(size.x / 2, size.y / 2),
        width: size.x,
        height: size.y * 1.22,
      ),
      _runTime,
      jumpHeight: jump.chaserHeight,
    );
  }
}
