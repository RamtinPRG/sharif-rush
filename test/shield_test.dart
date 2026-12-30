import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/game/core/run_session.dart';
import 'package:sharif_rush/game/systems/spawn_system.dart';

void main() {
  test('Shield absorbs exactly one hit without losing a life', () {
    final session = RunSession();
    expect(session.activateShield(), isTrue);
    expect(session.hasShield, isTrue);
    expect(session.resolveHit(), HitOutcome.shieldBlocked);
    expect(session.hasShield, isFalse);
    expect(session.lives, 3);
    expect(session.resolveHit(), HitOutcome.damaged);
    expect(session.lives, 2);
  });

  test('Shield does not stack and remains held during invulnerability', () {
    final session = RunSession()..tryHit();
    expect(session.activateShield(), isTrue);
    expect(session.activateShield(), isFalse);
    expect(session.resolveHit(), HitOutcome.ignored);
    expect(session.hasShield, isTrue);
    session.advance(1.5);
    expect(session.resolveHit(), HitOutcome.shieldBlocked);
    expect(session.lives, 2);
  });

  test('New runs start without shield and game over cannot acquire one', () {
    final session = RunSession();
    expect(session.hasShield, isFalse);
    for (var i = 0; i < 3; i++) {
      session.tryHit();
      session.advance(1.5);
    }
    expect(session.isGameOver, isTrue);
    expect(session.activateShield(), isFalse);
  });

  test('Every fifth row has a shield in a safe lane', () {
    final spawner = SpawnSystem(random: Random(4));
    for (var row = 1; row <= 50; row++) {
      final pattern = spawner.nextPattern();
      expect(pattern.isShield, row % SpawnSystem.shieldEveryRows == 0);
      expect(pattern.obstacles.containsKey(pattern.collectibleLane), isFalse);
    }
  });
}
