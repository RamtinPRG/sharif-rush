import 'dart:ui';

import 'package:flame/components.dart';

import '../core/track_geometry.dart';
import '../core/world_motion.dart';

/// One continuous overhead campus illustration, aligned to the logical lanes.
class TrackComponent extends Component {
  TrackComponent(this.motion, this.ground) : super(priority: -20);

  final WorldMotion motion;
  final Image ground;
  TrackGeometry _track = const TrackGeometry(0, 0);
  double _distance = 0;
  final Map<String, Paragraph> _labels = {};
  final Paint _signPaint = Paint()..color = const Color(0xFF1F5147);
  final Paint _signBorder = Paint()
    ..color = const Color(0xFFE9CF93)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1;

  final Paint _texturePaint = Paint()..filterQuality = FilterQuality.medium;
  final Paint _linePaint = Paint()..color = const Color(0x996E5136);

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _track = TrackGeometry(size.x, size.y);
    _disposeLabels();
    if (size.x <= 0) return;
    for (final name in ['SUT', 'CE', 'LIB', 'AZADI']) {
      final builder = ParagraphBuilder(
        ParagraphStyle(
          textAlign: TextAlign.center,
          fontSize: size.x * 0.022,
          fontWeight: FontWeight.w800,
          maxLines: 1,
        ),
      )..pushStyle(TextStyle(color: const Color(0xFFFFF1D1)));
      builder.addText(name);
      _labels[name] = builder.build()
        ..layout(ParagraphConstraints(width: size.x * 0.104));
    }
  }

  void _disposeLabels() {
    for (final label in _labels.values) {
      label.dispose();
    }
    _labels.clear();
  }

  @override
  void onRemove() {
    _disposeLabels();
    super.onRemove();
  }

  @override
  void update(double dt) {
    // Use exactly the same world motion as obstacles and pickups.
    _distance += dt * motion.speed;
  }

  @override
  void render(Canvas canvas) {
    final track = _track;
    if (track.width <= 0 || track.height <= 0) return;

    final tileHeight = track.width * ground.height / ground.width;
    final phase = (_distance * track.height) % (2 * tileHeight);
    // Mirroring alternate tiles joins identical edges without a visible jump.
    for (
      var row = (-phase / tileHeight).floor();
      phase + row * tileHeight < track.height;
      row++
    ) {
      canvas.save();
      canvas.translate(0, phase + row * tileHeight);
      if (row.isOdd) {
        canvas.translate(0, tileHeight);
        canvas.scale(1, -1);
      }
      _drawTile(canvas, tileHeight);
      canvas.restore();
      final top = phase + row * tileHeight;
      _drawSign(
        canvas,
        row.isEven ? 'SUT' : 'CE',
        true,
        top + tileHeight * 0.24,
      );
      _drawSign(
        canvas,
        row.isEven ? 'LIB' : 'AZADI',
        false,
        top + tileHeight * 0.71,
      );
    }

    // Small inset lane marks keep the three running lanes legible without
    // turning the pedestrian walkway into a highway.
    final spacing = track.laneWidth * 0.64;
    final dashHeight = spacing * 0.26;
    final lineWidth = track.width * 0.006;
    final offset = (_distance * track.height) % spacing;
    for (var lane = 1; lane < TrackGeometry.laneCount; lane++) {
      final x = track.roadLeft + lane * track.laneWidth;
      for (var y = offset - spacing; y < track.height; y += spacing) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x - lineWidth / 2, y, lineWidth, dashHeight),
            Radius.circular(lineWidth / 2),
          ),
          _linePaint,
        );
      }
    }
  }

  void _drawSign(Canvas canvas, String name, bool left, double y) {
    final label = _labels[name];
    if (label == null) return;
    final width = _track.width * 0.104;
    final x = left
        ? _track.roadLeft / 2
        : (_track.roadRight + _track.width) / 2;
    final box = Rect.fromCenter(
      center: Offset(x, y),
      width: width,
      height: _track.width * 0.045,
    );
    final plaque = RRect.fromRectAndRadius(box, const Radius.circular(3));
    canvas.drawRRect(plaque, _signPaint);
    canvas.drawRRect(plaque, _signBorder);
    canvas.drawParagraph(label, Offset(box.left, y - label.height / 2));
  }

  void _drawTile(Canvas canvas, double height) {
    // The source tile is 1024 x 1536. Its central paving begins at x=175
    // and ends at x=849. Map each region to the collision system's unchanged
    // track geometry; never allow decorative scenery to occupy a lane.
    const sourceEdges = [0.0, 175 / 1024, 849 / 1024, 1.0];
    final destEdges = [0.0, _track.roadLeft, _track.roadRight, _track.width];
    for (var i = 0; i < 3; i++) {
      canvas.drawImageRect(
        ground,
        Rect.fromLTRB(
          sourceEdges[i] * ground.width,
          0,
          sourceEdges[i + 1] * ground.width,
          ground.height.toDouble(),
        ),
        Rect.fromLTRB(destEdges[i], 0, destEdges[i + 1], height),
        _texturePaint,
      );
    }
  }
}
