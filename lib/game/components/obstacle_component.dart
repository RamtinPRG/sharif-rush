import 'dart:ui';

import 'package:flame/sprite.dart';

import '../art/campus_art.dart';

import '../core/item_types.dart';
import 'scrolling_entity.dart';

class ObstacleComponent extends ScrollingEntity {
  ObstacleComponent({
    required super.lane,
    required super.motion,
    required this.type,
    this.sprite,
  }) : super(widthFactor: 0.66, heightRatio: 0.9);

  final ObstacleType type;
  final Sprite? sprite;
  final Paint _paint = Paint();

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;

    final artwork = sprite;
    if (artwork != null) {
      _paint.color = const Color(0x49372315);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.55, h * 0.63),
          width: w * 0.87,
          height: h * 0.82,
        ),
        _paint,
      );
      drawSpriteFitted(
        canvas,
        artwork,
        Rect.fromCenter(
          center: Offset(w / 2, h / 2),
          width: w,
          height: h * 1.10,
        ),
      );
      return;
    }

    switch (type) {
      case ObstacleType.cone:
        _paint.color = const Color(0xFFF08B40);
        final cone = Path()
          ..moveTo(w * 0.5, 0)
          ..lineTo(w * 0.88, h * 0.82)
          ..lineTo(w * 0.12, h * 0.82)
          ..close();
        canvas.drawPath(cone, _paint);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(0, h * 0.78, w, h * 0.22),
            Radius.circular(w * 0.08),
          ),
          _paint,
        );
        _paint.color = const Color(0xFFFFEAD4);
        canvas.drawRect(
          Rect.fromLTWH(w * 0.34, h * 0.4, w * 0.32, h * 0.13),
          _paint,
        );
        break;
      case ObstacleType.crate:
        _paint.color = const Color(0xFFBD8552);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(0, 0, w, h),
            Radius.circular(w * 0.08),
          ),
          _paint,
        );
        _paint.color = const Color(0xFF795032);
        canvas.drawRect(Rect.fromLTWH(w * 0.43, 0, w * 0.14, h), _paint);
        canvas.drawRect(Rect.fromLTWH(0, h * 0.43, w, h * 0.14), _paint);
        break;
      case ObstacleType.bin:
        _paint.color = const Color(0xFF246E65);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.08, h * 0.12, w * 0.84, h * 0.88),
            Radius.circular(w * 0.11),
          ),
          _paint,
        );
        _paint.color = const Color(0xFF8AC1A5);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(0, 0, w, h * 0.22),
            Radius.circular(w * 0.08),
          ),
          _paint,
        );
        break;
    }
  }
}
