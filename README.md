# android-3d-game

A 3D Android arcade game built with **Godot 4.8**.

## Team
- **Instinct** — lead developer: code, project setup, builds, GitHub.
- **ChatGPT** — technical director: architecture, planning, review.
- **Muse** — QA: play-testing, bug reports, acceptance checks.
- **Marwan** — project owner.

## Current build — Arcade Core v0.4
Endless three-lane runner. Swipe left/right to change lane, swipe up or tap to jump. Obstacles
speed up as the score climbs; one hit ends the run and Restart starts a new one immediately.
Collectible coins add score (one every third spawn). Best score is stored on the device.

v0.4 adds two obstacle kinds (a tall barrier you must dodge and a low one you jump), a scrolling
road surface and rails for speed feel, a lane-change lean on the player, and an on-screen input
indicator (bottom left) so a device test shows whether gestures arrive.

Version 0.4.0, versionCode 6, `com.mrawannmansour.game3d`, arm64-v8a, minSdk 24, targetSdk 36.

## Layout
```
project.godot          Godot project file
scenes/main.tscn       world, player, HUD
scenes/obstacle.tscn   obstacle prefab
scenes/coin.tscn       coin pickup prefab
scripts/game.gd        run state, scoring, spawning, input, UI
scripts/player.gd      movement, lanes, jump, death
scripts/obstacle.gd    obstacle motion
scripts/coin.gd        coin motion and pickup
docs/BUILD.md          toolchain and build commands
```
