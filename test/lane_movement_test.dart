import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/game/core/lane_movement.dart';
import 'package:sharif_rush/game/core/track_geometry.dart';

void main() {
  test('Player starts in the center lane', () {
    final movement = LaneMovement();
    expect(movement.targetLane, 1);
    expect(movement.lanePosition, 1.0);
  });

  test('Movement stays within the three lanes', () {
    final movement = LaneMovement();
    movement.moveBy(-1);
    movement.moveBy(-1);
    expect(movement.targetLane, 0);
    movement.update(1);
    expect(movement.lanePosition, 0.0);

    movement.moveBy(1);
    movement.moveBy(1);
    movement.moveBy(1);
    expect(movement.targetLane, 2);
    movement.update(1);
    expect(movement.lanePosition, 2.0);
  });

  test('Lane changes are smooth and do not overshoot', () {
    final movement = LaneMovement()..moveBy(1);
    movement.update(0.1);
    expect(movement.lanePosition, closeTo(1.5, 1e-9));
    movement.update(1);
    expect(movement.lanePosition, 2.0);
  });

  test('Rapid opposite swipes redirect the current motion', () {
    final movement = LaneMovement()..moveBy(1);
    movement.update(0.1);
    movement.moveBy(-1);
    movement.update(0.1);
    expect(movement.lanePosition, closeTo(1, 1e-9));
  });

  test('Lane centers scale with screen dimensions', () {
    const track = TrackGeometry(400, 800);
    expect(track.laneCenter(1), closeTo(200, 1e-9));
    expect(track.laneCenter(0), closeTo(200 - track.laneWidth, 1e-9));
    expect(track.laneCenter(2), closeTo(200 + track.laneWidth, 1e-9));
    expect(track.playerY, 624);
  });
}
