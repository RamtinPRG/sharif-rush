import 'package:material_ui/material_ui.dart';

import '../game/art/campus_art.dart';
import '../game/core/runner_character.dart';

/// A static vignette made from the same textures as the playable world.
/// The title screen therefore introduces the actual overhead visual style,
/// rather than using a separate splash illustration or loading another game.
class CampusTitleArt extends StatelessWidget {
  const CampusTitleArt({
    super.key,
    required this.height,
    this.character = RunnerCharacter.student,
  });

  final double height;
  final RunnerCharacter character;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final scale = (w / 390).clamp(0.65, 1.15).toDouble();
          return Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.hardEdge,
            children: [
              Image.asset(
                'assets/images/campus/ground_strip.png',
                fit: BoxFit.cover,
                alignment: Alignment.center,
                cacheWidth: 768,
              ),
              _sprite(
                x: w * 0.30,
                y: height * 0.25,
                width: 40 * scale,
                crop: const Rect.fromLTWH(479, 458, 296, 343),
                atlas: 'items_overhead',
                atlasSize: const Size(1254, 1254),
              ),
              _sprite(
                x: w * 0.69,
                y: height * 0.43,
                width: 54 * scale,
                crop: const Rect.fromLTWH(90, 88, 282, 290),
                atlas: 'items_overhead',
                atlasSize: const Size(1254, 1254),
              ),
              _sprite(
                x: w * 0.50,
                y: height * 0.69,
                width: 70 * scale,
                crop: RunnerArtLayout.frameRects(character).first,
                atlas: RunnerArtLayout.atlasName(character),
                atlasSize: RunnerArtLayout.atlasSize(character),
                shadow: true,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _sprite({
    required double x,
    required double y,
    required double width,
    required Rect crop,
    required String atlas,
    required Size atlasSize,
    bool shadow = false,
  }) {
    final scale = width / crop.width;
    final height = crop.height * scale;
    return Positioned(
      left: x - width / 2,
      top: y - height / 2,
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          if (shadow)
            Positioned(
              left: width * 0.1,
              top: height * 0.24,
              width: width * 0.84,
              height: height * 0.62,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0x44000000),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          Positioned(
            left: -crop.left * scale,
            top: -crop.top * scale,
            width: atlasSize.width * scale,
            height: atlasSize.height * scale,
            child: Image.asset(
              'assets/images/campus/$atlas.png',
              fit: BoxFit.fill,
            ),
          ),
        ],
      ),
    );
  }
}
