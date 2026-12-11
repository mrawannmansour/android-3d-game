# Build notes

Verified toolchain (December 2026):

| Component | Version |
| --- | --- |
| Godot | 4.8-stable (official linux x86_64 build, `4.8.stable.official.6b1d9928d`) |
| Export templates | 4.8.stable (`android_debug.apk`, `android_release.apk`) |
| JDK | Temurin 17 |
| Android SDK | platforms;android-36, build-tools;36.1.0, platform-tools |
| Renderer | Mobile (Vulkan) |

`project.godot` must keep `rendering/textures/vram_compression/import_etc2_astc=true`; without it
Godot refuses the Android export with an empty "configuration errors" message.

## Build an APK

```sh
export JAVA_HOME=/path/to/jdk17
export ANDROID_HOME=/path/to/android-sdk
godot --headless --path . --import
godot --headless --path . --export-debug "Android" build/game.apk
```

Editor settings (`~/.config/godot/editor_settings-4.8.tres`) need
`export/android/android_sdk_path`, `export/android/java_sdk_path`, `export/android/debug_keystore`,
`export/android/debug_keystore_user` and `export/android/debug_keystore_pass`.

The export uses the prebuilt Android template, so no Gradle run is needed and memory stays low.

## Package

- id: `com.mrawannmansour.game3d`
- arm64-v8a only, minSdk 24, targetSdk 36
- debug keystore signs local builds; a release keystore is needed before publishing to a store.

## Headless smoke test

```sh
godot --headless --path . --quit-after 400
```

Runs the game loop for 400 frames without a GPU and fails loudly on script errors.
