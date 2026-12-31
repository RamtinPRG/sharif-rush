import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../art/campus_art.dart';

import '../core/jump_motion.dart';
import '../core/lane_movement.dart';
import '../core/run_session.dart';
import '../core/track_geometry.dart';

class PlayerComponent extends PositionComponent {
  PlayerComponent(
    this.movement,
    this.session, {
    JumpMotion? jump,
    this.frames = const [],
  }) : jump = jump ?? JumpMotion(),
       super(anchor: Anchor.center, priority: 1);

  final LaneMovement movement;
  final RunSession session;
  final JumpMotion jump;
  final List<Sprite> frames;
  double _runTime = 0;
  final Paint _shieldPaint = Paint()..style = PaintingStyle.stroke;
  TrackGeometry _track = const TrackGeometry(0, 0);
  final Paint _bodyPaint = Paint()..color = const Color(0xFF71BCE5);
  final Paint _backpackPaint = Paint()..color = const Color(0xFFE9B85B);

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _track = TrackGeometry(size.x, size.y);

    final playerWidth = math.min(_track.laneWidth * 0.58, size.y * 0.08);
    this.size.setValues(playerWidth, playerWidth * 1.15);
    _syncPosition();
  }

  @override
  void update(double dt) {
    super.update(dt);
    movement.update(dt);
    _runTime += dt;
    _syncPosition();
  }

  void _syncPosition() {
    position.setValues(
      _track.laneCenter(movement.lanePosition),
      _track.playerY,
    );
  }

  @override
  void render(Canvas canvas) {
    final groundBox = Rect.fromCenter(
      center: Offset(size.x / 2, size.y / 2),
      width: size.x,
      height: size.y * 1.22,
    );
    final height = jump.height;
    final raised = raisedRunnerBox(groundBox, height);
    final scale = jumpVisualScale(height);
    if (session.hasShield) {
      _shieldPaint
        ..color = const Color(0xCC8AFFF0)
        ..strokeWidth = math.max(1.5, size.x * 0.06);
      canvas.drawOval(
        Rect.fromCenter(
          center: raised.center,
          width: size.x * 1.3 * scale,
          height: size.y * 1.45 * scale,
        ),
        _shieldPaint,
      );
    }
    // Blink during invulnerability without changing the shadow or hitbox.
    final visible =
        !session.isInvulnerable ||
        (session.invulnerabilityRemaining * 12).floor().isEven;

    if (frames.isNotEmpty) {
      drawRunningSprite(
        canvas,
        frames,
        groundBox,
        _runTime,
        jumpHeight: height,
        visible: visible,
      );
      return;
    }

    drawRunnerShadow(canvas, groundBox, height);
    if (!visible) return;

    canvas.save();
    canvas.translate(raised.center.dx, raised.center.dy);
    canvas.scale(scale);
    canvas.translate(-size.x / 2, -size.y / 2);
    // Geometric fallback for isolated component tests.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.x, size.y),
        Radius.circular(size.x * 0.2),
      ),
      _bodyPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.x * 0.2, size.y * 0.35, size.x * 0.6, size.y * 0.46),
        Radius.circular(size.x * 0.12),
      ),
      _backpackPaint,
    );
    canvas.restore();
  }
}
