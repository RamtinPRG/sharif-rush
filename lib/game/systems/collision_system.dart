import 'dart:ui';

import 'package:flame/components.dart';

import '../components/collectible_component.dart';
import '../components/obstacle_component.dart';
import '../components/player_component.dart';
import '../components/scrolling_entity.dart';
import '../components/shield_component.dart';
import '../core/run_session.dart';

enum CollisionFeedback { coin, shieldPickup, shieldBlocked, damage }

class CollisionEvent {
  const CollisionEvent(this.kind, this.position, {this.amount = 0});

  final CollisionFeedback kind;
  final Offset position;
  final int amount;
}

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
    void Function(CollisionEvent)? onEvent,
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
      onEvent?.call(
        CollisionEvent(
          CollisionFeedback.coin,
          Offset(item.position.x, item.position.y),
          amount: item.coinValue,
        ),
      );
      item.removeFromParent();
    }

    for (final shield in contacts.whereType<ShieldComponent>()) {
      if (!shield.claimContact()) continue;
      if (session.activateShield()) {
        onEvent?.call(
          CollisionEvent(
            CollisionFeedback.shieldPickup,
            Offset(shield.position.x, shield.position.y),
          ),
        );
      }
      shield.removeFromParent();
    }

    for (final obstacle in contacts.whereType<ObstacleComponent>()) {
      // A correctly timed jump clears low obstacles without spending a
      // shield. Do not claim the contact yet: landing while the obstacle
      // still overlaps the runner must still be able to cause damage.
      if (player.jump.height >= obstacle.type.jumpClearance) continue;
      if (!obstacle.claimContact()) continue;
      // An obstacle is resolved at most once, even during invulnerability.
      // Keep it visible until it scrolls offscreen.
      final outcome = session.resolveHit();
      final kind = switch (outcome) {
        HitOutcome.ignored => null,
        HitOutcome.shieldBlocked => CollisionFeedback.shieldBlocked,
        HitOutcome.damaged => CollisionFeedback.damage,
      };
      if (kind != null) {
        onEvent?.call(
          CollisionEvent(kind, Offset(player.position.x, player.position.y)),
        );
      }
      if (session.isGameOver) break;
    }
  }
}
