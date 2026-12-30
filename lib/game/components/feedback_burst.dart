import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../systems/collision_system.dart';

/// A short-lived world-space ring, particles and floating text.
class FeedbackBurst extends Component {
  FeedbackBurst(this.event, this.radius) : super(priority: 10);

  static const double duration = 0.70;
  final CollisionEvent event;
  final double radius;
  final Paint _paint = Paint();
  double _elapsed = 0;
  final Map<int, Paragraph> _labels = {};
  static const _fadeSteps = 8;

  Color get _color => switch (event.kind) {
    CollisionFeedback.coin => const Color(0xFFFFDC75),
    CollisionFeedback.shieldPickup ||
    CollisionFeedback.shieldBlocked => const Color(0xFF8AFFF0),
    CollisionFeedback.damage => const Color(0xFFFF7B75),
  };

  String get _label => switch (event.kind) {
    CollisionFeedback.coin => '+${event.amount}',
    CollisionFeedback.shieldPickup => 'SHIELD',
    CollisionFeedback.shieldBlocked => 'BLOCKED',
    CollisionFeedback.damage => '-1 LIFE',
  };

  @override
  void update(double dt) {
    _elapsed += dt;
    if (_elapsed >= duration) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final progress = (_elapsed / duration).clamp(0.0, 1.0).toDouble();
    final color = _color.withAlpha(((1 - progress) * 255).round());
    final center = event.position;

    _paint
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, radius * 0.08);
    canvas.drawCircle(center, radius * (0.28 + progress * 0.9), _paint);

    _paint.style = PaintingStyle.fill;
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final distance = radius * (0.25 + progress);
      canvas.drawCircle(
        center + Offset(math.cos(angle) * distance, math.sin(angle) * distance),
        math.max(0.5, radius * 0.08 * (1 - progress)),
        _paint,
      );
    }

    final labelWidth = radius * 5;
    final step = ((1 - progress) * _fadeSteps).ceil();
    if (step <= 0) return;

    // Reuse a small number of layouts through each effect's fade. A fully
    // continuous alpha change would otherwise rebuild text every frame.
    final paragraph = _labels.putIfAbsent(step, () {
      final labelColor = _color.withAlpha((step / _fadeSteps * 255).round());
      final builder = ParagraphBuilder(
        ParagraphStyle(
          textAlign: TextAlign.center,
          fontSize: math.max(12.0, radius * 0.43),
          fontWeight: FontWeight.w800,
        ),
      )..pushStyle(TextStyle(color: labelColor));
      builder.addText(_label);
      return builder.build()..layout(ParagraphConstraints(width: labelWidth));
    });

    final labelTop = center.dy - radius * (0.7 + progress);
    final backgroundWidth = math.min(labelWidth, paragraph.longestLine + 16);
    _paint.color = const Color(0xDD17272E)
        .withAlpha((step / _fadeSteps * 220).round());
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx, labelTop + paragraph.height / 2),
          width: backgroundWidth,
          height: paragraph.height + 6,
        ),
        const Radius.circular(8),
      ),
      _paint,
    );
    canvas.drawParagraph(
      paragraph,
      Offset(center.dx - labelWidth / 2, labelTop),
    );
  }

  @override
  void onRemove() {
    for (final paragraph in _labels.values) {
      paragraph.dispose();
    }
    _labels.clear();
    super.onRemove();
  }
}
