import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/game/core/run_session.dart';

void main() {
  test('Run begins with three lives and zero coins', () {
    final session = RunSession();
    expect(session.lives, 3);
    expect(session.coins, 0);
    expect(session.isInvulnerable, isFalse);
    expect(session.isGameOver, isFalse);
  });

  test('Damage starts a 1.5 second invulnerability window', () {
    final session = RunSession();
    expect(session.tryHit(), isTrue);
    expect(session.lives, 2);
    expect(session.invulnerabilityRemaining, 1.5);
    expect(session.tryHit(), isFalse);

    session.advance(1);
    expect(session.tryHit(), isFalse);
    session.advance(0.5);
    expect(session.isInvulnerable, isFalse);
    expect(session.tryHit(), isTrue);
    expect(session.lives, 1);
  });

  test('A player can collect items while invulnerable', () {
    final session = RunSession()..tryHit();
    session.collect(5);
    session.collect(30);

    expect(session.coins, 35);
    expect(session.lives, 2);
    expect(session.isInvulnerable, isTrue);
  });

  test('The third damaging hit ends the run', () {
    final session = RunSession();
    for (var i = 0; i < 3; i++) {
      expect(session.tryHit(), isTrue);
      session.advance(1.5);
    }
    expect(session.lives, 0);
    expect(session.isGameOver, isTrue);
    expect(session.tryHit(), isFalse);
    session.collect(50);
    expect(session.coins, 0);
  });

  test('Score depends on distance, not collected coins', () {
    final session = RunSession();
    session.advance(1, distanceDelta: 0.55);
    expect(session.score, 55);
    session.collect(50);
    expect(session.score, 55);
    expect(session.coins, 50);
    session.advance(1, distanceDelta: 0.45);
    expect(session.score, 100);
  });

  test('Score freezes after game over', () {
    final session = RunSession();
    session.advance(1, distanceDelta: 0.5);
    for (var i = 0; i < 3; i++) {
      session.tryHit();
      session.advance(1.5);
    }
    session.advance(5, distanceDelta: 5);
    expect(session.score, 50);
  });

  test('Timer does not become negative', () {
    final session = RunSession()..tryHit();
    session.advance(10);
    expect(session.invulnerabilityRemaining, 0);
  });
}
