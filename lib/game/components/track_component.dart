import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../core/track_geometry.dart';
import '../core/world_motion.dart';

class TrackComponent extends Component {
  TrackComponent(this.motion) : super(priority: -20);

  final WorldMotion motion;
  TrackGeometry _track = const TrackGeometry(0, 0);
  double _scrollPhase = 0;

  final Paint _groundPaint = Paint()..color = const Color(0xFF638653);
  final Paint _pathPaint = Paint()..color = const Color(0xFFC9A889);
  final Paint _paverPaint = Paint()..color = const Color(0x887D5948);
  final Paint _roadPaint = Paint()..color = const Color(0xFF535B5D);
  final Paint _curbPaint = Paint()..color = const Color(0xFFD8CCB4);
  final Paint _linePaint = Paint()..color = const Color(0xFFE5E1D8);

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _track = TrackGeometry(size.x, size.y);
  }

  @override
  void update(double dt) {
    // Measured in screen heights per second, independent of resolution.
    _scrollPhase = (_scrollPhase + dt * motion.speed) % 0.1;
  }

  @override
  void render(Canvas canvas) {
    final track = _track;
    if (track.width <= 0 || track.height <= 0) return;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, track.width, track.height),
      _groundPaint,
    );
    final curbWidth = track.width * 0.012;
    final pathWidth = track.width * 0.035;
    canvas.drawRect(
      Rect.fromLTRB(
        track.roadLeft - curbWidth - pathWidth,
        0,
        track.roadRight + curbWidth + pathWidth,
        track.height,
      ),
      _pathPaint,
    );
    canvas.drawRect(
      Rect.fromLTRB(
        track.roadLeft - curbWidth,
        0,
        track.roadRight + curbWidth,
        track.height,
      ),
      _curbPaint,
    );
    canvas.drawRect(
      Rect.fromLTRB(track.roadLeft, 0, track.roadRight, track.height),
      _roadPaint,
    );

    // Brick-colored paving seams move with the lane markings. Decorative
    // shoulders keep the academic campus identity without changing geometry.
    final paverSpacing = track.height * 0.05;
    final paverThickness = math.max(1.0, track.width * 0.0025);
    for (
      var y = (_scrollPhase * track.height) % paverSpacing - paverSpacing;
      y < track.height;
      y += paverSpacing
    ) {
      canvas.drawRect(
        Rect.fromLTWH(
          track.roadLeft - curbWidth - pathWidth,
          y,
          pathWidth,
          paverThickness,
        ),
        _paverPaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(
          track.roadRight + curbWidth,
          y,
          pathWidth,
          paverThickness,
        ),
        _paverPaint,
      );
    }

    final dashHeight = track.height * 0.055;
    final dashSpacing = track.height * 0.1;
    final lineWidth = track.width * 0.006;
    for (var lane = 1; lane < TrackGeometry.laneCount; lane++) {
      final x = track.roadLeft + lane * track.laneWidth;
      for (
        var y = _scrollPhase * track.height - dashSpacing;
        y < track.height;
        y += dashSpacing
      ) {
        canvas.drawRect(
          Rect.fromLTWH(x - lineWidth / 2, y, lineWidth, dashHeight),
          _linePaint,
        );
      }
    }
  }
}
