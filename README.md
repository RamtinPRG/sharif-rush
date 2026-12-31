# Sharif Rush

Sharif Rush is an original portrait-mode, three-lane endless runner built in
Flutter with Flame for the mobile game assignment. A student runs through a
stylized Sharif University campus while a campus security guard follows behind.

## How to play

- Open **Store** to buy and equip cosmetic characters using earned coins.
- Tap **Play** to begin in the center lane with three lives. The help icon
  on the title screen opens the quick control guide.
- Swipe left or right to move one lane. Repeated swipes cannot move the runner
  beyond the outer lanes.
- Swipe up to jump over obstacles. Time the jump carefully: taller obstacles
  require more height. You can still switch lanes and collect items in the air.
- Avoid cones, crates and trash bins. Pick up campus items to earn coins.
- An unprotected obstacle hit costs one life; the runner briefly blinks while
  invulnerable. Losing all three lives ends the run.
- Pick up a turquoise shield to block one otherwise damaging hit.
- Tap the pause icon (or Android Back) to freeze the game. Backgrounding also
  pauses it; after returning, tap **Resume** explicitly.
- Restart from the pause or game-over menu for a new run.

The score measures distance, not coins. The game-over screen displays the final
score and earned coins, and the menu displays the permanent best score and coin
balance. Ending or explicitly abandoning a run banks its earnings exactly once.

## Character store

All five characters use identical movement, jump mechanics and hitboxes.
The Student is permanently free and selected on a fresh install. Purchases
use previously banked in-game coins only, unlock the character permanently,
and equip it immediately. Previously unlocked characters can be equipped
for free. The title vignette and next run display the selected character.

| Character | Outfit | Coins |
| --- | --- | ---: |
| Student | Blue hoodie, yellow backpack | Free |
| Athlete | Burgundy varsity jacket | 150 |
| Scholar | Teal hijab, cream coat | 350 |
| Hacker | Charcoal techwear, cyan accents | 650 |
| Explorer | Orange vest, tan bucket hat | 1000 |

The shop stays in the menu state, so title music continues. It can be
dismissed with its back arrow or the device Back gesture. No real-money
purchases, external services or network access are required.

## Build and run

Use a Flutter SDK with Dart compatible with the project's `pubspec.yaml`
(Dart ^3.14.0), an Android SDK, and JDK 17. Dependencies and their resolved
versions are declared in `pubspec.yaml` and `pubspec.lock`.

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

For the Android submission build:

```bash
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.
The release build uses the Android debug signing configuration for assignment
testing, not a production distribution key. Network access may be required to
fetch build dependencies, but not to play the installed game.

## Project structure

| Location | Responsibility |
| --- | --- |
| `lib/main.dart` | Load the permanent profile and launch the app. |
| `lib/app/` | Four game states, transitions, HUD, menus and swipe gestures. |
| `lib/game/sharif_rush_game.dart` | Flame lifecycle, component updates and simulation loop. |
| `lib/game/core/` | Lane movement, jump motion, geometry, run state, profile and character catalog. |
| `lib/game/systems/` | Collision resolution, controlled random spawning and difficulty. |
| `lib/game/components/` | Player, chaser, track, scenery, hazards, collectibles and effects. |
| `lib/game/art/` | Shared local sprite loading and rendering helpers. |
| `lib/services/` | Local profile persistence and platform audio interface. |
| `assets/images/campus/` | Original campus artwork. |
| `android/app/src/main/` | Portrait Android activity and offline SoundPool audio. |
| `test/` | Model, system, collision integration and widget tests. |

## Movement and collisions

The game uses three equally spaced lane centers derived from the viewport.
The player moves smoothly toward the selected lane rather than teleporting.
Forward movement is simulated by scrolling the world toward the runner.
The Flame update loop subdivides frames into steps of at most 1/60 second
and limits catch-up to 0.25 seconds.

Collisions use centered axis-aligned bounding boxes scaled to 85% of logical
component dimensions. Contacts are resolved once per object, even if Flame
defers removal. Collectibles remain available during damage invulnerability.
A collected item is removed, whereas an obstacle remains visible until it
scrolls offscreen. Each run starts with a fresh world and center lane.

Jump height follows a smooth parabolic arc over 0.78 seconds, followed by a
0.12-second landing recovery. The centered hitbox stays the same size;
obstacle contacts are skipped only while the jump clears their height
requirement (cone: 35%, crate: 50%, bin: 70% of the apex). Landing too early
can still cause a collision. Collectibles and shields remain available
throughout the jump. Upward swipes trigger one jump, horizontal swipes
change lanes, and downward swipes have no effect.

## Collectible values

| Item | Coins |
| --- | ---: |
| Notes | 5 |
| Book | 10 |
| Coffee | 15 |
| Phone | 20 |
| Laptop | 30 |
| Student card | 50 |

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
held shield. Gameplay effects and the four-frame running cycles are driven
by simulation time and stop when the run is paused or ended.

Short offline audio cues are played by Android SoundPool through a Flutter
method channel. A separate Android MediaPlayer plays the bundled title and
gameplay music at background volume. The title track loops while the menu is
visible, a new run starts the game track, pause/background interruptions
retain its position, and game over stops it. The game continues if audio is
unavailable.

The menu and each new run fade in over 220 ms, independently of the Flame
simulation; pause/resume retains the same game widget. The pause and game-over
panels retain their shorter entrance animations. Reduced-motion preferences
disable the transitions.

## State and persistence

The four states are menu, playing, paused and game over. Playing can be paused
and resumed; losing the last life while playing transitions to game over. Restart creates a new run; returning to the main menu removes
the old game. While paused, the engine and simulation are stopped, including
the invulnerability timer, distance, difficulty and spawn schedule.

`ProfileStore` uses SharedPreferences to store best score and total coins
together with unlocked character IDs and the equipped character in a JSON
record under `sharif_rush.profile.v1`. Old profiles retain their score and coins;
the original Student is the default when no valid selection is stored.
Purchases, equipment changes and completed runs save the entire profile.
Saves are serialized
and a failed write produces a warning instead of preventing play. Temporary
run data is not persisted; an in-progress run killed by the operating system
is not restored.

## Art and audio

See [asset credits](assets/CREDITS.md). All campus sprites and audio cues
were generated for this project; the buildings are stylized fictional campus
architecture. The pursuer follows the runner decoratively and approaches as
lives decrease. The runner and chaser use separate four-frame running cycles
from one shared texture atlas, with identical visual anchors and unmodified
logical hitboxes. During a jump the sprite grows by up to 34% and rises
slightly, while its ground shadow shrinks, fades and softens. The guard
repeats the same jump arc 0.24 seconds later; both animations freeze on pause.
The game uses a top-down illustrated walkway with landscaped gardens, trees,
benches and campus roofs. Mirrored ground tiles scroll with the world speed;
the paved path is mapped precisely onto the unchanged three-lane geometry.
The runner, guard, hazards and items use matching overhead artwork. In-game
signs reference SUT, Computer Engineering, Azadi Street and the library.
The title screen uses the same overhead scene and sprites as gameplay,
with a flat scoreboard and consistent pause and results panels. Audio is
supported on Android; the game remains playable without audio.

The Android launcher uses custom overhead runner artwork with standard
density variants and an adaptive icon on Android 8.0 and later.

## Acceptance checks

Run the automated tests and complete the device checks in
[docs/ACCEPTANCE.md](docs/ACCEPTANCE.md) before submitting.
