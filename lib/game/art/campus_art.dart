import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../core/item_types.dart';

/// The shared, preloaded original sprite collection for a run.
class CampusArt {
  CampusArt._(this._sprites, this.runnerFrames, this.chaserFrames);

  static const runAtlasName = 'run_cycle';
  static const menuAssetName = 'menu_campus';

  final List<Sprite> runnerFrames;
  final List<Sprite> chaserFrames;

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
    final atlas = await loadImage('campus/$runAtlasName.png');
    List<Sprite> frames({required bool chaser}) => List.unmodifiable([
      for (final rect in RunCycle.frameRects(chaser: chaser))
        Sprite(
          atlas,
          srcPosition: Vector2(rect.left, rect.top),
          srcSize: Vector2(rect.width, rect.height),
        ),
    ]);
    return CampusArt._(
      Map.fromEntries(entries),
      frames(chaser: false),
      frames(chaser: true),
    );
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

/// Layout of the original 1536 × 1024, 4-column × 2-row sprite atlas.
/// A common source crop keeps every pose at the same scale and anchor.
class RunCycle {
  static const int frameCount = 4;
  static const int atlasWidth = 1536;
  static const int atlasHeight = 1024;
  static const double frameDuration = 0.105;

  static int frameIndex(double elapsedSeconds) {
    return (elapsedSeconds / frameDuration).floor() % frameCount;
  }

  static List<Rect> frameRects({required bool chaser}) => [
    for (var column = 0; column < frameCount; column++)
      Rect.fromLTWH(column * 384.0 + 60, (chaser ? 512.0 : 0.0) + 16, 264, 484),
  ];
}

final _runnerShadow = Paint()..color = const Color(0x44000000);

/// Real frame-by-frame animation using simulation time. Only the artwork
/// changes; the component's logical size and collision box are unchanged.
void drawRunningSprite(
  Canvas canvas,
  List<Sprite> frames,
  Rect box,
  double time,
) {
  if (frames.length != RunCycle.frameCount) return;

  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(box.center.dx, box.bottom - box.height * 0.10),
      width: box.width * 0.64,
      height: box.height * 0.10,
    ),
    _runnerShadow,
  );
  final bob = math.sin(time * math.pi * 8) * box.height * 0.012;
  drawSpriteFitted(
    canvas,
    frames[RunCycle.frameIndex(time)],
    box.shift(Offset(0, bob)),
  );
}
