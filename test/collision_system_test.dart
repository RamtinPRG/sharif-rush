import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/game/components/obstacle_component.dart';
import 'package:sharif_rush/game/core/item_types.dart';
import 'package:sharif_rush/game/core/world_motion.dart';
import 'package:sharif_rush/game/systems/collision_system.dart';

void main() {
  test('Hitbox uses the actual center and size of the component', () {
    final component = PositionComponent(
      anchor: Anchor.center,
      position: Vector2(100, 200),
      size: Vector2(40, 20),
    );
    final box = CollisionSystem.hitbox(component, scale: 1);
    expect(box.left, 80);
    expect(box.right, 120);
    expect(box.top, 190);
    expect(box.bottom, 210);
  });

  test('Actual geometric overlap determines collision', () {
    final player = PositionComponent(
      anchor: Anchor.center,
      position: Vector2(100, 200),
      size: Vector2(40, 40),
    );
    final obstacle = PositionComponent(
      anchor: Anchor.center,
      position: Vector2(130, 200),
      size: Vector2(40, 40),
    );
    expect(
      CollisionSystem.hitbox(player).overlaps(CollisionSystem.hitbox(obstacle)),
      isTrue,
    );

    obstacle.position.x = 150;
    expect(
      CollisionSystem.hitbox(player).overlaps(CollisionSystem.hitbox(obstacle)),
      isFalse,
    );
  });

  test('A scrolling entity can claim contact only once', () {
    final obstacle = ObstacleComponent(
      lane: 1,
      motion: WorldMotion(),
      type: ObstacleType.cone,
    );
    expect(obstacle.contactHandled, isFalse);
    expect(obstacle.claimContact(), isTrue);
    expect(obstacle.contactHandled, isTrue);
    expect(obstacle.claimContact(), isFalse);
  });
}
