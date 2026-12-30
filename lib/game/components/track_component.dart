import 'dart:ui';

import 'package:flame/components.dart';

import '../core/track_geometry.dart';
import '../core/world_motion.dart';

class TrackComponent extends Component {
  TrackComponent(this.motion);

  final WorldMotion motion;
  TrackGeometry _track = const TrackGeometry(0, 0);
  double _scrollPhase = 0;

  final Paint _groundPaint = Paint()..color = const Color(0xFF63886A);
  final Paint _roadPaint = Paint()..color = const Color(0xFF454E58);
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
