import 'dart:ui';

import 'package:flame/game.dart';

import 'components/player_component.dart';
import 'components/track_component.dart';
import 'core/lane_movement.dart';

/// The root of the Flame component tree and the game's update/render loop.
class SharifRushGame extends FlameGame {
  final LaneMovement movement = LaneMovement();

  @override
  Color backgroundColor() => const Color(0xFF202C34);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await addAll([TrackComponent(), PlayerComponent(movement)]);
  }

  void moveLeft() => movement.moveBy(-1);

  void moveRight() => movement.moveBy(1);
}
