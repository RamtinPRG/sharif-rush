import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/game/core/jump_motion.dart';

void main() {
  test('Jump rises to an apex and lands before the recovery ends', () {
    final jump = JumpMotion();
    expect(jump.height, 0);
    expect(jump.canJump, isTrue);
    expect(jump.tryJump(), isTrue);
    expect(jump.isJumping, isTrue);
    expect(jump.tryJump(), isFalse);

    jump.update(JumpMotion.duration / 4);
    expect(jump.height, closeTo(0.75, 1e-8));
    jump.update(JumpMotion.duration / 4);
    expect(jump.height, closeTo(1, 1e-8));
    jump.update(JumpMotion.duration / 4);
    expect(jump.height, closeTo(0.75, 1e-8));
    jump.update(JumpMotion.duration / 4 + 0.001);
    expect(jump.height, 0);
    expect(jump.isJumping, isFalse);
    expect(jump.tryJump(), isFalse);
    jump.update(JumpMotion.landingCooldown);
    expect(jump.tryJump(), isTrue);
  });

  test('Chaser repeats the same jump with a short delay', () {
    final jump = JumpMotion()..tryJump();
    jump.update(JumpMotion.chaserDelay);
    expect(jump.height, greaterThan(0));
    expect(jump.chaserHeight, 0);
    jump.update(JumpMotion.duration / 2);
    expect(jump.chaserHeight, closeTo(1, 1e-8));
    jump.update(JumpMotion.duration / 2 + 0.001);
    expect(jump.chaserHeight, 0);
  });

  test('A new jump does not interrupt the chaser landing', () {
    final jump = JumpMotion()..tryJump();
    jump.update(JumpMotion.duration + JumpMotion.landingCooldown + 0.001);
    final oldHeight = jump.chaserHeight;
    expect(oldHeight, greaterThan(0));
    expect(jump.tryJump(), isTrue);
    expect(jump.chaserHeight, oldHeight);
    jump.update(JumpMotion.chaserDelay);
    expect(jump.chaserHeight, closeTo(0, 1e-8));
    jump.update(JumpMotion.duration / 2);
    expect(jump.chaserHeight, closeTo(1, 1e-8));
  });
}
