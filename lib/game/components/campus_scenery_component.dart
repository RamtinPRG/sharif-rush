import 'dart:ui';

import 'package:flame/components.dart';

import '../art/campus_art.dart';
import '../core/track_geometry.dart';
import '../core/world_motion.dart';

/// A repeating strip of campus scenery, clipped to the two shoulders.
/// This component is decorative and never participates in collisions.
class CampusSceneryComponent extends Component {
  CampusSceneryComponent(this.motion, this.art) : super(priority: -10);

  final WorldMotion motion;
  final CampusArt art;
  TrackGeometry _track = const TrackGeometry(0, 0);
  double _phase = 0;

  // (sprite, side, normalized position, width as a fraction of screen width).
  static const _props = [
    ('building', -1, 0.02, 0.20),
    ('tree', 1, 0.08, 0.13),
    ('sign', 1, 0.24, 0.115),
    ('bench', -1, 0.27, 0.12),
    ('tree', -1, 0.46, 0.14),
    ('building', 1, 0.48, 0.20),
    ('lamp', -1, 0.64, 0.065),
    ('bench', 1, 0.72, 0.12),
    ('sign', -1, 0.83, 0.115),
    ('tree', 1, 0.92, 0.13),
    ('tree', -1, 1.03, 0.14),
    ('lamp', 1, 1.09, 0.065),
  ];

  static const double _cycle = 1.25;

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _track = TrackGeometry(size.x, size.y);
  }

  @override
  void update(double dt) {
    _phase = (_phase + motion.speed * dt) % _cycle;
  }

  @override
  void render(Canvas canvas) {
    final track = _track;
    if (track.width <= 0 || track.height <= 0) return;

    for (final (name, side, offset, widthFactor) in _props) {
      final width = track.width * widthFactor;
      final height = width * 1.25;
      final y = ((_phase + offset) % _cycle - 0.125) * track.height;
      final x = side < 0
          ? track.roadLeft * 0.46
          : track.roadRight + (track.width - track.roadRight) * 0.54;
      final box = Rect.fromCenter(
        center: Offset(x, y),
        width: width,
        height: height,
      );

      canvas.save();
      // Buildings may crop at the outside edge but cannot obstruct a lane.
      canvas.clipRect(
        side < 0
            ? Rect.fromLTRB(0, 0, track.roadLeft, track.height)
            : Rect.fromLTRB(track.roadRight, 0, track.width, track.height),
      );
      drawSpriteFitted(canvas, art[name], box);
      if (name == 'sign') {
        _drawSignLabel(canvas, box, side < 0 ? 'CE' : 'SHARIF');
      }
      canvas.restore();
    }
  }

  void _drawSignLabel(Canvas canvas, Rect box, String label) {
    final builder = ParagraphBuilder(
      ParagraphStyle(
        textAlign: TextAlign.center,
        fontSize: box.width * 0.135,
        fontWeight: FontWeight.w800,
      ),
    )..pushStyle(TextStyle(color: const Color(0xFF173B40)));
    builder.addText(label);
    final paragraph = builder.build()
      ..layout(ParagraphConstraints(width: box.width));
    canvas.drawParagraph(
      paragraph,
      Offset(box.left, box.center.dy - box.height * 0.1 - paragraph.height / 2),
    );
  }
}
