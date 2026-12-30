import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../core/item_types.dart';

/// The shared, preloaded original sprite collection for a run.
class CampusArt {
  CampusArt._(this._sprites);

  static const names = [
    'runner',
    'chaser',
    'cone',
    'crate',
    'bin',
    'notes',
    'book',
    'coffee',
    'phone',
    'laptop',
    'student_card',
    'tree',
    'bench',
    'building',
    'lamp',
    'sign',
  ];

  final Map<String, Sprite> _sprites;

  static Future<CampusArt> load(
    Future<Image> Function(String) loadImage,
  ) async {
    final entries = await Future.wait(
      names.map((name) async {
        final image = await loadImage('campus/$name.png');
        return MapEntry(name, Sprite(image));
      }),
    );
    return CampusArt._(Map.fromEntries(entries));
  }

  Sprite operator [](String name) => _sprites[name]!;

  Sprite obstacle(ObstacleType type) => this[type.name];

  Sprite collectible(CollectibleType type) =>
      this[type == CollectibleType.studentCard ? 'student_card' : type.name];
}

/// Fit a sprite into a rectangle with its original aspect ratio intact.
void drawSpriteFitted(Canvas canvas, Sprite sprite, Rect box) {
  if (box.width <= 0 || box.height <= 0) return;
  final factor = math.min(
    box.width / sprite.srcSize.x,
    box.height / sprite.srcSize.y,
  );
  sprite.render(
    canvas,
    position: Vector2(box.center.dx, box.center.dy),
    size: sprite.srcSize * factor,
    anchor: Anchor.center,
  );
}
