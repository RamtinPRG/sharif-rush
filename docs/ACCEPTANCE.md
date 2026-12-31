# Assignment acceptance checklist

This is a test procedure, not a claim that tests have passed. Check boxes after
observing each result on the final release candidate. Prefer a physical Android
phone; an emulator is useful for additional screen sizes.

## Automated checks

From the repository root:

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

- [ ] Analyzer completes without errors.
- [ ] All tests pass, including the collision integration tests and seeded
  two-minute spawn simulation.
- [ ] Release APK builds and installs successfully.
- [ ] The launcher shows the custom Sharif Rush icon (not the Flutter logo),
  with the student and backpack intact under round or rounded-square masks.

## Device checks

| Done | Scenario | Expected result |
| --- | --- | --- |
| [ ] | Open Store on a fresh profile | Five characters; Student selected and other characters locked, balance zero. |
| [ ] | Bank enough coins, then buy a character | Exact price deducted once, character unlocked and equipped; other locked characters cannot be bought without enough coins. |
| [ ] | Equip Student and then a previously purchased character | Selection changes for free, menu preview and next run match selected character. |
| [ ] | Finish a run and close/reopen the app after a purchase | Ownership, selected character, score and remaining coins persist. |
| [ ] | Open Store, scroll on a narrow phone, press Back | All five character tiles are reachable, buttons fit, menu music continues and Back returns to the title. |
| [ ] | Launch and tap Play | Portrait campus track, three lives, zero coins; score starts at zero and rises during play. |
| [ ] | Swipe left and right | One lane transition per gesture; player starts in center. |
| [ ] | Swipe up | Runner jumps once without changing lanes; grows at the apex and returns to ground size. |
| [ ] | Watch the guard and shadows during a jump | Guard jumps after a short delay; both ground shadows soften, shrink and return to normal as the characters land. |
| [ ] | Swipe up repeatedly while airborne | No double jump; another jump is available after landing recovery. |
| [ ] | Time jumps over cones, crates and bins | Adequate height clears the obstacle without spending a life or shield; jumping too early or too late can still cause damage. |
| [ ] | Swipe sideways during a jump, and swipe down | Sideways input changes lanes; downward input does nothing; items can still be collected. |
| [ ] | Pause during a jump, then resume or restart | Both jump arcs freeze during pause, continue on resume, and reset on restart. |
| [ ] | Keep swiping outward | Player stays inside the leftmost/rightmost lane. |
| [ ] | Hit an obstacle without a shield | Exactly one life is lost and damage feedback appears. |
| [ ] | Remain in the same obstacle or touch another within the damage window | No additional life is lost while invulnerable (1.5 seconds of active play). |
| [ ] | Hit another obstacle after the damage window | One more life is lost. |
| [ ] | Intercept a collectible | It disappears; the coin counter increases exactly once. |
| [ ] | Check different collectible types | Values follow the README table; coin pickup does not directly increase the distance score. |
| [ ] | Continue playing for a minute or longer | Speed increases then caps; automated test verifies the exact cap of 0.90 screen heights/s. |
| [ ] | Observe successive obstacle rows | No full-width blockade; each row offers a free lane and a collectible or shield. Automated tests verify the minimum safe gap. |
| [ ] | Pause mid-run for several seconds | Track, runner, chaser, obstacle positions, score, coins and timers freeze. Swipes are ignored. |
| [ ] | Tap Resume | Same run continues; existing positions, lives and coins are retained. |
| [ ] | Background the game, then reopen | Pause overlay appears and stays until explicitly resumed. |
| [ ] | Android Back during gameplay | Pauses; pressing Back again while paused does not resume or abandon the run. |
| [ ] | Reach zero lives | Game over appears; final score and earned coins match the run; simulation stops. |
| [ ] | Tap Play again (and also try Restart from pause) | New world, center lane, three lives, zero score and zero run coins; previous earnings are banked once. |
| [ ] | Return to menu, then close and reopen app | Best score and total coins are retained, including across two completed runs. |
| [ ] | Collect a shield, then hit an obstacle | Shield disappears from HUD; lives remain unchanged for the blocked collision. Next damaging hit costs one life. |
| [ ] | Test different device widths | Menu actions, HUD and three lanes remain visible and usable; no clipping or horizontal overflow. |
| [ ] | Turn on airplane mode and start a run | The installed game, local graphics, audio and profile saving work offline. |
| [ ] | Play with sound enabled | Pickup, shield and damage cues play; missing audio never prevents gameplay. |
| [ ] | Listen on the title screen, then tap Play | Title music loops; gameplay music replaces it and effects remain audible. |
| [ ] | Pause/resume; background and reopen | Music pauses with the game and continues from its position only after Resume. |
| [ ] | Finish, restart and return to menu | Music stops at game over, starts fresh on restart, and switches back to the menu track. |
| [ ] | Tap the title-screen help icon | A compact guide opens and dismisses without starting a run. |

## Visual polish regression checks

- [ ] The overhead title vignette loads and the Play button fits a narrow screen.
- [ ] All five selectable runners and the guard cycle through four different poses without clipping,
  unintended position jumps, or changing their collision geometry.
- [ ] Visual frames, moving scenery and feedback freeze immediately on pause
  and continue from their former position on resume.
- [ ] Ground tiles scroll continuously with obstacles, with no gaps or
  visible scenery entering the three lanes.
- [ ] Overhead hazards, collectibles and characters are readable at narrow
  and wide portrait sizes; scaling during jumps does not enlarge hitboxes.
- [ ] HUD hearts, coin count and shield indicator agree with the numeric state;
  long score and coin counters fit without wrapping or overlapping.
- [ ] Title, run-entry, pause and game-over transitions leave all buttons usable; the
  results panel emphasizes the final score and accurately reports run coins.
- [ ] Campus labels and floating feedback remain readable, including at the
  left and right lane boundaries.
- [ ] Restart repeatedly and play for several minutes without degraded frame
  rate or missing artwork.

Some scenarios (especially contacts during the invulnerability window) may be
difficult to reproduce on demand in a random live run. The deterministic
collision tests cover these exact cases in addition to device playtesting.

## Before packaging

- [ ] Verify asset credits and README describe the implementation accurately.
- [ ] Verify the repository has the latest committed version and no missing
  tracked assets or lockfile.
- [ ] Record a demonstration no longer than 60 seconds showing gameplay,
  controls, a jump, a pickup, damage, pause/resume and game over.
- [ ] Prepare the release APK and cleaned source archive.
- [ ] Confirm the GitHub and video links are accessible to the grader.
- [ ] Submit the required file(s) and links through Quera.
