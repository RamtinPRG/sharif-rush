import 'dart:ui';

import '../core/world_motion.dart';
import 'scrolling_entity.dart';

/// A one-hit protective power-up spawned in a free lane.
class ShieldComponent extends ScrollingEntity {
  ShieldComponent({required int lane, required WorldMotion motion})
    : super(lane: lane, motion: motion, widthFactor: 0.46, heightRatio: 1);

  final Paint _paint = Paint();

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final center = Offset(w / 2, h / 2);
    _paint
      ..style = PaintingStyle.fill
      ..color = const Color(0x664FE1D0);
    canvas.drawCircle(center, w * 0.64, _paint);

    final shield = Path()
      ..moveTo(w * 0.5, 0)
      ..lineTo(w * 0.94, h * 0.18)
      ..lineTo(w * 0.83, h * 0.62)
      ..quadraticBezierTo(w * 0.75, h * 0.84, w * 0.5, h)
      ..quadraticBezierTo(w * 0.25, h * 0.84, w * 0.17, h * 0.62)
      ..lineTo(w * 0.06, h * 0.18)
      ..close();
    _paint.color = const Color(0xFF218C8A);
    canvas.drawPath(shield, _paint);
    _paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.08
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFB7FFF2);
    canvas.drawPath(shield, _paint);
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.28, h * 0.5)
        ..lineTo(w * 0.44, h * 0.65)
        ..lineTo(w * 0.73, h * 0.34),
      _paint,
    );
    _paint.style = PaintingStyle.fill;
  }
}
