import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../core/item_types.dart';
import '../core/runner_character.dart';

/// The shared, preloaded original sprite collection for a run.
class CampusArt {
  CampusArt._(
    this._sprites,
    this.runnerFrames,
    this.chaserFrames,
    this.groundTexture,
  );

  static const legacyRunAtlasName = 'run_cycle';
  static const runAtlasName = 'run_cycle_overhead';
  static const itemAtlasName = 'items_overhead';
  static const groundAssetName = 'ground_strip';
  static const menuAssetName = 'menu_campus';

  final List<Sprite> runnerFrames;
  final List<Sprite> chaserFrames;
  final Image groundTexture;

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
    Future<Image> Function(String) loadImage, {
    RunnerCharacter character = RunnerCharacter.student,
  }) async {
    final textures = await Future.wait([
      loadImage('campus/$runAtlasName.png'),
      loadImage('campus/$itemAtlasName.png'),
      loadImage('campus/$groundAssetName.png'),
      if (!character.isDefault)
        loadImage('campus/${RunnerArtLayout.outfitAtlasName}.png'),
    ]);
    final atlas = textures[0];
    final items = textures[1];
    final sprites = {
      for (final entry in ItemAtlas.rects.entries)
        entry.key: Sprite(
          items,
          srcPosition: Vector2(entry.value.left, entry.value.top),
          srcSize: Vector2(entry.value.width, entry.value.height),
        ),
    };
    List<Sprite> frames(Image image, List<Rect> rects) => List.unmodifiable([
      for (final rect in rects)
        Sprite(
          image,
          srcPosition: Vector2(rect.left, rect.top),
          srcSize: Vector2(rect.width, rect.height),
        ),
    ]);
    return CampusArt._(
      sprites,
      frames(
        character.isDefault ? atlas : textures[3],
        RunnerArtLayout.frameRects(character),
      ),
      frames(atlas, RunCycle.frameRects(chaser: true)),
      textures[2],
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
      Rect.fromLTWH(column * 384.0 + 22, (chaser ? 512.0 : 0.0) + 16, 340, 480),
  ];
}

/// Shared crop definitions for Flame gameplay and Flutter shop previews.
/// The four non-default characters occupy successive rows of a 4×4 atlas.
abstract final class RunnerArtLayout {
  static const outfitAtlasName = 'runner_outfits';
  static const outfitAtlasSize = Size(1024, 1536);

  static String atlasName(RunnerCharacter character) =>
      character.isDefault ? CampusArt.runAtlasName : outfitAtlasName;

  static Size atlasSize(RunnerCharacter character) =>
      character.isDefault ? const Size(1536, 1024) : outfitAtlasSize;

  static List<Rect> frameRects(RunnerCharacter character) {
    if (character.isDefault) return RunCycle.frameRects(chaser: false);
    final row = character.index - 1;
    return [
      for (var column = 0; column < RunCycle.frameCount; column++)
        Rect.fromLTWH(column * 256.0 + 8, row * 384.0 + 16, 240, 360),
    ];
  }
}

/// Tight, non-overlapping crops of the 1254 x 1254 overhead item atlas.
/// Keeping each object's original aspect ratio prevents distorted icons.
class ItemAtlas {
  static const int size = 1254;
  static const rects = {
    'cone': Rect.fromLTWH(90, 88, 282, 290),
    'crate': Rect.fromLTWH(468, 64, 320, 332),
    'bin': Rect.fromLTWH(861, 64, 324, 330),
    'notes': Rect.fromLTWH(85, 462, 284, 326),
    'book': Rect.fromLTWH(479, 458, 296, 343),
    'coffee': Rect.fromLTWH(892, 449, 263, 353),
    'phone': Rect.fromLTWH(128, 858, 211, 339),
    'laptop': Rect.fromLTWH(450, 854, 354, 346),
    'student_card': Rect.fromLTWH(851, 879, 340, 279),
  };
}

final _runnerShadow = Paint();

/// Render-only perspective cue. Gameplay coordinates and hitbox remain fixed.
double jumpVisualScale(double height) => 1 + 0.34 * height;

Rect raisedRunnerBox(Rect box, double height) {
  final scale = jumpVisualScale(height);
  return Rect.fromCenter(
    center: box.center.translate(0, -box.height * 0.10 * height),
    width: box.width * scale,
    height: box.height * scale,
  );
}

/// The shadow stays on the ground, becoming smaller, lighter and softer
/// as the body rises. Its offset also separates it from the airborne sprite.
void drawRunnerShadow(Canvas canvas, Rect box, double height) {
  _runnerShadow
    ..color = Color.fromARGB((68 - 34 * height).round(), 0, 0, 0)
    ..maskFilter = height > 0.02
        ? MaskFilter.blur(BlurStyle.normal, box.width * 0.055 * height)
        : null;
  canvas.drawOval(
    Rect.fromCenter(
      center:
          box.center +
          Offset(
            box.width * (0.04 + 0.16 * height),
            box.height * (0.10 + 0.12 * height),
          ),
      width: box.width * 0.82 * (1 - 0.20 * height),
      height: box.height * 0.65 * (1 - 0.20 * height),
    ),
    _runnerShadow,
  );
}

/// Real frame-by-frame animation using simulation time. While airborne the
/// runner holds a stride pose; only the sprite is scaled, not the hitbox.
void drawRunningSprite(
  Canvas canvas,
  List<Sprite> frames,
  Rect box,
  double time, {
  double jumpHeight = 0,
  bool visible = true,
}) {
  if (frames.length != RunCycle.frameCount) return;

  drawRunnerShadow(canvas, box, jumpHeight);
  if (!visible) return;

  final raised = raisedRunnerBox(box, jumpHeight);
  final bob =
      math.sin(time * math.pi * 8) * box.height * 0.012 * (1 - jumpHeight);
  final frame = jumpHeight > 0.05 ? 0 : RunCycle.frameIndex(time);
  drawSpriteFitted(canvas, frames[frame], raised.shift(Offset(0, bob)));
}
