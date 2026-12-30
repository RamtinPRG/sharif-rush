import 'dart:ui';

import 'package:flame/components.dart';

import '../components/collectible_component.dart';
import '../components/obstacle_component.dart';
import '../components/player_component.dart';
import '../components/scrolling_entity.dart';
import '../core/run_session.dart';

/// AABB collision checks in game coordinates. All entities have a center
/// anchor and share the same parent coordinate system.
class CollisionSystem {
  static Rect hitbox(PositionComponent component, {double scale = 0.85}) {
    return Rect.fromCenter(
      center: Offset(component.position.x, component.position.y),
      width: component.size.x * scale,
      height: component.size.y * scale,
    );
  }

  void resolve({
    required PlayerComponent player,
    required Iterable<ScrollingEntity> entities,
    required RunSession session,
  }) {
    if (session.isGameOver || player.size.x <= 0) return;

    final playerBounds = hitbox(player);
    // Take a snapshot before scheduling any component removals.
    final contacts = entities
        .where(
          (entity) =>
              !entity.contactHandled &&
              entity.size.x > 0 &&
              playerBounds.overlaps(hitbox(entity)),
        )
        .toList();

    // Collectibles are independent of damage and remain collectible while
    // invulnerable.
    for (final item in contacts.whereType<CollectibleComponent>()) {
      if (!item.claimContact()) continue;
      session.collect(item.coinValue);
      item.removeFromParent();
    }

    for (final obstacle in contacts.whereType<ObstacleComponent>()) {
      if (!obstacle.claimContact()) continue;
      // An obstacle is resolved at most once, even during invulnerability.
      // Keep it visible until it scrolls offscreen.
      session.tryHit();
      if (session.isGameOver) break;
    }
  }
}
