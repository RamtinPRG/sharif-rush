import 'dart:ui';

import 'package:flame/sprite.dart';

import '../art/campus_art.dart';

import '../core/item_types.dart';
import 'scrolling_entity.dart';

class CollectibleComponent extends ScrollingEntity {
  CollectibleComponent({
    required super.lane,
    required super.motion,
    required this.type,
    this.sprite,
  }) : super(widthFactor: 0.4, heightRatio: 1);

  final CollectibleType type;
  final Sprite? sprite;
  final Paint _paint = Paint();

  int get coinValue => type.coinValue;

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final center = Offset(w / 2, h / 2);

    final artwork = sprite;
    if (artwork != null) {
      // Bright rings distinguish rewards from hazards on the warm paving.
      _paint.color = const Color(0x664A6432);
      canvas.drawCircle(center, w * 0.64, _paint);
      _paint
        ..color = const Color(0xFFF9E68E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.065;
      canvas.drawCircle(center, w * 0.60, _paint);
      _paint.style = PaintingStyle.fill;
      drawSpriteFitted(canvas, artwork, Rect.fromLTWH(0, 0, w, h));
      return;
    }

    // Geometric fallback for isolated component tests.
    _paint.color = switch (type) {
      CollectibleType.notes => const Color(0xFFF3DA83),
      CollectibleType.book => const Color(0xFFE9A15F),
      CollectibleType.coffee => const Color(0xFFE2B99C),
      CollectibleType.phone => const Color(0xFF92C7DB),
      CollectibleType.laptop => const Color(0xFFC6B5E5),
      CollectibleType.studentCard => const Color(0xFFF6D55D),
    };
    canvas.drawCircle(center, w / 2, _paint);
    _paint.color = const Color(0xFF364453);

    // The number encodes the item value until the artwork is added.
    final builder = ParagraphBuilder(
      ParagraphStyle(
        textAlign: TextAlign.center,
        fontSize: w * 0.4,
        fontWeight: FontWeight.w700,
      ),
    )..pushStyle(TextStyle(color: _paint.color));
    builder.addText('${type.coinValue}');
    final paragraph = builder.build()..layout(ParagraphConstraints(width: w));
    canvas.drawParagraph(paragraph, Offset(0, (h - paragraph.height) / 2));
  }
}
