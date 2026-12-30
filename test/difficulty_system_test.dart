import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/game/core/world_motion.dart';
import 'package:sharif_rush/game/systems/difficulty_system.dart';

void main() {
  test('Difficulty starts at the initial speed', () {
    expect(DifficultySystem.speedAt(0), DifficultySystem.initialSpeed);
  });

  test('Speed increases linearly until the cap', () {
    expect(DifficultySystem.speedAt(30), closeTo(0.73, 1e-9));
    expect(DifficultySystem.speedAt(60), DifficultySystem.maximumSpeed);
    expect(DifficultySystem.speedAt(1000), DifficultySystem.maximumSpeed);
  });

  test('World motion advances using simulation time', () {
    final motion = WorldMotion();
    expect(motion.speed, 0.55);
    motion.advance(30);
    expect(motion.elapsedSeconds, 30);
    expect(motion.speed, closeTo(0.73, 1e-9));
  });

  test('Row clearance allows two lane transitions plus reaction margin', () {
    final freeTimeAtMaxSpeed =
        (DifficultySystem.minimumRowDistance -
            DifficultySystem.verticalClearance) /
        DifficultySystem.maximumSpeed;
    expect(
      freeTimeAtMaxSpeed,
      closeTo(
        DifficultySystem.twoLaneChangeTime + DifficultySystem.reactionMargin,
        1e-9,
      ),
    );
  });
}
