# sharif_rush

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Gameplay tuning

All forward speeds use normalized screen heights per second, independently of
the phone's resolution. Active simulation time is used for difficulty.

- Initial speed: 0.55 screen heights/s
- Acceleration: 0.006 screen heights/s²
- Maximum speed: 0.90 screen heights/s (reached at about 58.3 seconds)
- Lane movement: 5 lanes/s (0.2 seconds per lane)
- Distance score: floor(distance in screen heights × 100)
- Collectible coins: independent of score
- Starting lives: 3; damage invulnerability: 1.5 seconds

Speed follows v(t) = min(0.55 + 0.006t, 0.90). The road, entities,
distance score and spawn scheduler all use the same simulation speed.

Each obstacle row uses one of the six nonempty, nonblocking three-lane masks.
New rows are separated by at least 0.82 screen heights: 0.90 × (0.4 + 0.3)
+ 0.19. This allows for a two-lane transition, a 0.3-second reaction margin,
and conservative vertical hitbox/mounting clearance at maximum speed.
The interval naturally shortens as speed increases, while the minimum
spatial gap remains constant. Actual fairness also depends on player inputs
and device performance, so playtesting is necessary.

### Shield power-up and feedback

Every fifth obstacle row has a shield in its free lane instead of a coin
collectible. A shield absorbs exactly one otherwise damaging collision;
it does not stack, and it does not consume a charge during ordinary
post-damage invulnerability. The HUD and turquoise ring indicate a
held shield. Gameplay effects and the mirrored running cycle are driven
by simulation time and stop when the run is paused or ended.

Short offline audio cues are played by Android SoundPool through a Flutter
method channel. The game continues if audio is unavailable.
