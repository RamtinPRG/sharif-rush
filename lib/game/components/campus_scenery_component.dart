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
  final Map<String, Paragraph> _signLabels = {};
  double _labelWidth = 0;

  // Sprite, side, normalized position, width fraction and optional sign text.
  static const _props = [
    ('building', -1, 0.02, 0.20, null),
    ('tree', 1, 0.08, 0.13, null),
    ('sign', 1, 0.24, 0.115, 'SUT'),
    ('bench', -1, 0.27, 0.12, null),
    ('sign', -1, 0.43, 0.115, 'CE'),
    ('building', 1, 0.48, 0.20, null),
    ('lamp', -1, 0.64, 0.065, null),
    ('bench', 1, 0.72, 0.12, null),
    ('tree', -1, 0.80, 0.14, null),
    ('tree', 1, 0.92, 0.13, null),
    ('sign', -1, 1.03, 0.115, 'AZADI'),
    ('sign', 1, 1.09, 0.115, 'LIB'),
  ];

  static const double _cycle = 1.25;

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _track = TrackGeometry(size.x, size.y);
    final labelWidth = size.x * 0.115 * 0.72;
    if (labelWidth == _labelWidth) return;
    _disposeLabels();
    _labelWidth = labelWidth;
    if (labelWidth <= 0) return;

    // Layout labels once per viewport width, not once per render frame.
    for (final (_, _, _, _, label) in _props) {
      if (label == null || _signLabels.containsKey(label)) continue;
      final builder = ParagraphBuilder(
        ParagraphStyle(
          textAlign: TextAlign.center,
          fontSize: labelWidth * 0.24,
          fontWeight: FontWeight.w800,
          maxLines: 1,
        ),
      )..pushStyle(TextStyle(color: const Color(0xFF173B40)));
      builder.addText(label);
      _signLabels[label] = builder.build()
        ..layout(ParagraphConstraints(width: labelWidth));
    }
  }

  void _disposeLabels() {
    for (final paragraph in _signLabels.values) {
      paragraph.dispose();
    }
    _signLabels.clear();
  }

  @override
  void onRemove() {
    _disposeLabels();
    _labelWidth = 0;
    super.onRemove();
  }

  @override
  void update(double dt) {
    _phase = (_phase + motion.speed * dt) % _cycle;
  }

  @override
  void render(Canvas canvas) {
    final track = _track;
    if (track.width <= 0 || track.height <= 0) return;

    for (final (name, side, offset, widthFactor, label) in _props) {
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
      if (label != null) {
        final paragraph = _signLabels[label];
        if (paragraph != null) {
          canvas.drawParagraph(
            paragraph,
            Offset(
              box.center.dx - _labelWidth / 2,
              box.center.dy - box.height * 0.1 - paragraph.height / 2,
            ),
          );
        }
      }
      canvas.restore();
    }
  }
}
