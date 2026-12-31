# Asset credits

The original 16 PNG sprites in `assets/images/campus/` were generated specifically
for Sharif Rush using OpenAI image generation, then cropped from the
original transparent atlas and resized for mobile use. No third-party
game asset packs or photos were used. Campus buildings are fictional,
stylized interpretations of university architecture rather than exact
reproductions. No real person's likeness is intended.

- Characters: runner and campus security chaser.
- Hazards: cone, crate and trash bin.
- Collectibles: notes, textbook, coffee, phone, laptop and student card.
- Environment: tree, bench, building, lamp and directional sign.

The ground illustration, HUD, signs and gameplay logic are rendered in
Flutter/Flame. The sprites are bundled locally, so the game works offline.

## Sound effects

Original arcade sound cues were generated with OpenAI Sound, then trimmed,
volume-adjusted and exported as short local WAV clips in the Android raw
resources directory. The shield badge and visual feedback are original
procedurally drawn game artwork. No existing game soundtrack is used.

## Background music

- `music_menu.ogg`: original warm instrumental title-screen loop (about 24 seconds).
- `music_game.ogg`: original upbeat instrumental gameplay loop (about 32 seconds).

Both tracks were generated specifically for this project with
[OpenAI Sound via ChatGPT](https://chatgpt.com/), edited with a short wrap
crossfade and encoded as Ogg Vorbis for offline Android playback. No existing
song or external music pack was used. The generation source and its terms
are listed below.

## Source links

- Campus sprite atlas: [OpenAI ChatGPT image generation](https://chatgpt.com/).
- Original sound effects: [OpenAI Sound via ChatGPT](https://chatgpt.com/).

These generated assets were created for use in this assignment, not copied from
an existing game or downloaded from a stock asset library. There is no separate
third-party asset-pack license to attribute. Framework dependencies retain
their own licenses; this statement does not grant a license to the whole project.


## Visual polish assets

- `run_cycle.png`: original eight-pose sprite atlas (four student running
  frames and four campus guard running frames), generated with references to
  the project's existing character artwork. No external character art used.
- `menu_campus.png`: original generated campus illustration, inspired by
  the red-brick rectangular gateway and white vertical pillars of Sharif
  University's entrance. The architecture is stylized, not a photograph or
  an exact reconstruction.
- Architectural visual reference:
  [entrance gate project portfolio](https://cdnc.heyzine.com/files/uploaded/bb5cb7ea51880f0842c311a83b5ec475671d6e80.pdf#page=44).
  Only general architectural features informed the illustration; no source
  photograph, rendering or logo is included in the game.
- Generated with [ChatGPT image generation](https://chatgpt.com/) for this
  project; see the [OpenAI terms](https://openai.com/policies/terms-of-use/).


## Top-down visual redesign

Three new original PNG textures were generated for Sharif Rush with
[ChatGPT image generation](https://chatgpt.com/):

- `ground_strip.png`: continuous illustrated campus pavement, gardens,
  trees, benches and brick roofs.
- `run_cycle_overhead.png`: eight overhead running poses, four per character.
- `items_overhead.png`: nine overhead hazard and collectible sprites.

The previous artwork remains in the repository as original development
assets; only the new textures are preloaded into the active gameplay scene.
No third-party game artwork was used for this redesign.

The refined title screen now reuses the overhead ground, runner and item
textures directly. The former gateway illustration remains a development asset.
No new art, fonts or external UI assets are required.

## Character store artwork

- `runner_outfits.png`: original transparent 1024 × 1536 spritesheet,
  four running poses each for the Athlete, Scholar, Hacker and Explorer.
  Generated specifically for Sharif Rush with
  [ChatGPT image generation](https://chatgpt.com/) using the project's own
  overhead runner style as reference. No existing game characters or
  third-party art used. The default Student and pursuing guard retain the
  original overhead running atlas.

## Launcher icon

The custom Android launcher artwork was generated for Sharif Rush with
[ChatGPT image generation](https://chatgpt.com/) using the project's own
overhead Student sprite as a visual reference. The artwork is bundled in
Android resources at the five standard launcher densities and as an adaptive
icon for Android 8.0 and later. No third-party artwork or logo is included.
