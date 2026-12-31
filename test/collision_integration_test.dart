import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/game/components/collectible_component.dart';
import 'package:sharif_rush/game/components/obstacle_component.dart';
import 'package:sharif_rush/game/components/player_component.dart';
import 'package:sharif_rush/game/components/scrolling_entity.dart';
import 'package:sharif_rush/game/components/shield_component.dart';
import 'package:sharif_rush/game/core/item_types.dart';
import 'package:sharif_rush/game/core/jump_motion.dart';
import 'package:sharif_rush/game/core/lane_movement.dart';
import 'package:sharif_rush/game/core/run_session.dart';
import 'package:sharif_rush/game/core/world_motion.dart';
import 'package:sharif_rush/game/systems/collision_system.dart';

// Record removal requests without needing a mounted Flame game.
class _TestCollectible extends CollectibleComponent {
  _TestCollectible(CollectibleType type)
    : super(lane: 1, motion: WorldMotion(), type: type);

  int removalRequests = 0;

  @override
  void removeFromParent() {
    removalRequests++;
  }
}

class _TestShield extends ShieldComponent {
  _TestShield() : super(lane: 1, motion: WorldMotion());

  int removalRequests = 0;

  @override
  void removeFromParent() {
    removalRequests++;
  }
}

T _place<T extends PositionComponent>(T component, {double x = 100}) {
  component.position.setValues(x, 200);
  component.size.setValues(40, 40);
  return component;
}

ObstacleComponent _obstacle({
  double x = 100,
  ObstacleType type = ObstacleType.cone,
}) => _place(
  ObstacleComponent(lane: 1, motion: WorldMotion(), type: type),
  x: x,
);

void main() {
  late RunSession session;
  late PlayerComponent player;
  late CollisionSystem system;
  late List<CollisionEvent> events;

  setUp(() {
    session = RunSession();
    player = _place(PlayerComponent(LaneMovement(), session));
    system = CollisionSystem();
    events = [];
  });

  tearDown(() => session.dispose());

  void resolve(List<ScrollingEntity> entities) {
    system.resolve(
      player: player,
      entities: entities,
      session: session,
      onEvent: events.add,
    );
  }

  test('Misses do not damage; each overlapping obstacle is handled once', () {
    final missed = _obstacle(x: 150);
    final hit = _obstacle();
    resolve([missed, hit]);

    expect(missed.contactHandled, isFalse);
    expect(hit.contactHandled, isTrue);
    expect(session.lives, 2);
    expect(events.map((event) => event.kind), [CollisionFeedback.damage]);

    final ignored = _obstacle();
    resolve([hit, ignored]);
    expect(ignored.contactHandled, isTrue);
    expect(session.lives, 2);

    session.advance(RunSession.invulnerabilityDuration);
    resolve([hit, ignored]);
    expect(session.lives, 2);
    resolve([_obstacle()]);
    expect(session.lives, 1);
    expect(events, hasLength(2));
  });

  test('Apex clears all obstacles without losing a shield or life', () {
    session.activateShield();
    expect(player.jump.tryJump(), isTrue);
    player.jump.update(JumpMotion.duration / 2);
    final obstacles = ObstacleType.values
        .map((type) => _obstacle(type: type))
        .toList();
    resolve(obstacles);

    expect(session.lives, 3);
    expect(session.hasShield, isTrue);
    expect(obstacles.map((item) => item.contactHandled), everyElement(isFalse));
    expect(events, isEmpty);

    final item = _place(_TestCollectible(CollectibleType.book));
    resolve([item]);
    expect(session.coins, 10);
    expect(item.contactHandled, isTrue);
  });

  test('Landing on an overlapping obstacle still causes damage', () {
    final obstacle = _obstacle();
    player.jump.tryJump();
    player.jump.update(JumpMotion.duration / 2);
    resolve([obstacle]);
    expect(obstacle.contactHandled, isFalse);
    expect(session.lives, 3);

    player.jump.update(JumpMotion.duration / 2 + 0.001);
    resolve([obstacle]);
    expect(obstacle.contactHandled, isTrue);
    expect(session.lives, 2);
  });

  test('A low jump clears a cone but not a taller bin', () {
    final cone = _obstacle();
    final bin = _obstacle(type: ObstacleType.bin);
    player.jump.tryJump();
    player.jump.update(0.10);
    resolve([cone, bin]);
    expect(cone.contactHandled, isFalse);
    expect(bin.contactHandled, isTrue);
    expect(session.lives, 2);
  });

  test('Every collectible awards its fixed value exactly once', () {
    resolve([_obstacle()]);
    expect(session.isInvulnerable, isTrue);
    final items = CollectibleType.values
        .map((type) => _place(_TestCollectible(type)))
        .toList();

    resolve(items);
    resolve(items);

    expect(session.coins, 130);
    expect(session.score, 0);
    expect(session.lives, 2);
    expect(items.map((item) => item.removalRequests), everyElement(1));
    expect(items.map((item) => item.contactHandled), everyElement(isTrue));
    expect(
      events
          .where((event) => event.kind == CollisionFeedback.coin)
          .map((event) => event.amount),
      orderedEquals([5, 10, 15, 20, 30, 50]),
    );
  });

  test('Shield pickup removes its entity and absorbs a single hit', () {
    final shield = _place(_TestShield());
    resolve([shield]);
    resolve([shield]);
    expect(shield.removalRequests, 1);
    expect(session.hasShield, isTrue);

    resolve([_obstacle()]);
    expect(session.hasShield, isFalse);
    expect(session.lives, 3);

    resolve([_obstacle()]);
    expect(session.lives, 2);
    expect(events.map((event) => event.kind), [
      CollisionFeedback.shieldPickup,
      CollisionFeedback.shieldBlocked,
      CollisionFeedback.damage,
    ]);
  });

  test('Three separated damaging contacts end the run', () {
    for (var i = 0; i < 3; i++) {
      resolve([_obstacle()]);
      session.advance(RunSession.invulnerabilityDuration);
    }

    expect(session.isGameOver, isTrue);
    expect(session.lives, 0);
    expect(events, hasLength(3));

    final item = _place(_TestCollectible(CollectibleType.notes));
    resolve([item]);
    expect(session.coins, 0);
    expect(item.contactHandled, isFalse);
  });
}
