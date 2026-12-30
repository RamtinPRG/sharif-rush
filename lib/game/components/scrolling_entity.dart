import 'dart:math' as math;

import 'package:flame/components.dart';

import '../core/track_geometry.dart';
import '../core/world_motion.dart';

/// Base for world objects that travel down a fixed lane.
abstract class ScrollingEntity extends PositionComponent {
  ScrollingEntity({
    required this.lane,
    required this.motion,
    required this.widthFactor,
    required this.heightRatio,
  }) : super(anchor: Anchor.center);

  final int lane;
  final WorldMotion motion;
  final double widthFactor;
  final double heightRatio;

  TrackGeometry _track = const TrackGeometry(0, 0);
  double _normalizedY = -0.12;
  bool _contactHandled = false;

  bool get contactHandled => _contactHandled;

  /// A contact is claimed immediately, even if Flame defers removal.
  bool claimContact() {
    if (_contactHandled) return false;
    _contactHandled = true;
    return true;
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _track = TrackGeometry(size.x, size.y);
    final width = math.min(_track.laneWidth * widthFactor, _track.height * 0.1);
    this.size.setValues(width, width * heightRatio);
    _syncPosition();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_track.height <= 0) return;

    _normalizedY += motion.speed * dt;
    _syncPosition();

    // Remove only after the object's trailing edge leaves the screen.
    if (position.y - size.y / 2 > _track.height) {
      removeFromParent();
    }
  }

  void _syncPosition() {
    position.setValues(
      _track.laneCenter(lane.toDouble()),
      _normalizedY * _track.height,
    );
  }
}
