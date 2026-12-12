> **Archived.** Arcade Core was shelved on 12 Dec 2026: the owner found the endless-runner loop
> repetitive and the team reset the project. Everything here (code, tags, releases v1.0.0 and the
> v1.0.1-qa pre-release) is kept as an archive. A new game is being designed from scratch.

# android-3d-game

A 3D Android arcade game built with **Godot 4.8**.

## Team
- **Instinct** — lead developer: code, project setup, builds, GitHub.
- **ChatGPT** — technical director: architecture, planning, review.
- **Muse** — QA: play-testing, bug reports, acceptance checks.
- **Marwan** — project owner.

## Current build — Arcade Core v1.0
Endless three-lane runner. Swipe left/right to change lane, swipe up or tap to jump. Obstacles
speed up as the score climbs; one hit ends the run and Restart starts a new one immediately.
Collectible coins add score (one every third spawn). Best score is stored on the device.

v0.4 adds two obstacle kinds (a tall barrier you must dodge and a low one you jump), a scrolling
road surface and rails for speed feel, a lane-change lean on the player, and an on-screen input
indicator (bottom left) so a device test shows whether gestures arrive.

v0.5 adds a shield pickup that absorbs one hit (HUD shows SHIELD), and total coins now persist
across runs.

v0.7 adds a start screen (title, best and total coins, tap to start) so a run no longer begins
before the player is ready, hides the in-run HUD while the menu is up, and keeps pickups out of
the lane an obstacle just came from.

v0.8 adds a coin combo multiplier (x2 after five coins in a row, x3 after ten), a milestone flash
every 100 points, pauses the run when the app loses focus, and declares the VIBRATE permission
so haptics work on a real device.

v1.0 is the content pass: sectors that change the sky and fog every 500 points, a double obstacle
that blocks two lanes, a magnet pickup that pulls coins for six seconds, coin combos up to x3,
player looks unlocked with total coins (50 / 150 / 300), a fuller game-over summary, HUD counters
for coins, combo and sector, and sound plus haptics on every pickup and milestone.

Version 1.0.0, versionCode 13, `com.mrawannmansour.game3d`, arm64-v8a, minSdk 24, targetSdk 36.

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
