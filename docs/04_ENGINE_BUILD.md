# 04 — Native engine and build architecture
## Decision
Godot 4 stable, typed GDScript for portable game/client and tools, optional Kotlin Godot Android plugin v2 for OS services and second-screen host. Prefer Compatibility renderer for first prototype and Android baseline; benchmark Mobile renderer for 3D overworld before choosing. Use Godot's 3D orthographic field with tile-grid collision, billboard character sprites and pixel art battles. Native custom rendering rather than emulating the DS. A portable asset IR is the boundary between ROM formats and the game. Native OS and renderer choices are provisional until M0 spike; keep the campaign platform-independent.

## Repository shape to implement
```
client/project.godot
client/core/{state,commands,save,clock,registry,events}/
client/game/{world,battle,academy,story,npc,economy,weather}/
client/ui/{main,pokegear,shared,accessibility}/
client/platform/{desktop,android,display,input,storage}/
client/addons/zipangu_android/        # export integration, not proprietary assets
native/android/                     # Kotlin/Gradle plugin, tests
importer/{core,adapters,ir,fixtures}/ # read-only readers, shared runtime import
content/{maps,quests,dialogue,trainers,items}/
local_assets/                       # ignored, regenerated
art_original/                       # rights-cleared original art only
build/                              # ignored export output
```
Godot project autoloads only composition root and single StateStore, Clock, CommandBus and AssetRegistry as appropriate. Core has no UI nodes or device dependencies. Use explicit dependency injection for tests. WorldRenderer and BattleRenderer observe immutable view models; state mutations only through command handlers. Lower-screen view is data-driven and can be rendered by Godot Controls or native Android UI, never a second game state. Typed adapters return structured errors and capabilities. No network server needed. Optional multiplayer not a release requirement; preserve event boundaries without building netcode prematurely.

## Toolchain and commands (templates; verify installed versions)
Pin Godot stable version and export templates, Git, Python, JDK/SDK/NDK and Gradle wrapper in `toolchain.lock.json`; no unverified version numbers. On Windows use native Godot and SDK, WSL optional for tools only; on Bazzite use user-space binaries or toolbox/distrobox, avoid immutable OS modifications. Android plugin v2 uses Gradle export; pin AAR and exact Godot API, target SDK according to distribution requirements and test arm64 on device. Debug signing local, release signing key out of repo. Use separate export presets: Windows Desktop, Linux Desktop, Android Debug, Android Release. Include no private cache in exports.
```
python tools/validate.py
python -m unittest discover -s tests -v
godot --version
godot --headless --path client --editor --import --quit
# after Codex implements these scripts and presets:
godot --headless --path client --script res://tests/run_all.gd
godot --headless --path client --export-debug "Android Debug" ../build/zipangu-debug.apk
adb install -r build/zipangu-debug.apk
adb shell dumpsys display
```
Commands are intended setup/acceptance commands, not already working Godot builds. Resolve executable naming and paths on host; never assert success without logs. Export Windows and Linux builds similarly using validated preset names and absolute paths. Record build SHA-256, dependencies, ROM adapter versions, content revision and actual tests. Native desktop dual-window and Android physical dual-display have different adapters but same UI contract (doc 16).

## Rendering and memory
Use map chunks, explicit asset ownership, nearest-neighbour sampling, pixel-snapped orthographic camera and reference-scaled animation. Default 60 fps, 30 fps battery option; upper native aspect correct, lower independently scales. Use bounded texture/mesh/audio caches and async staging only for I/O/decode, commit on game thread. Keep collision and warp state loaded before arrival. Profile real devices; targets (not measured): 60 fps median normal play, p95 frame time <= 25 ms at 60 mode, 30 fps fallback; under 1 GB game memory in standard Android slice initially, tune after device profiling, no sustained stalls, thermal or OOM crashes. Track PSS, cold start, map transitions, peak import disk, frame p95 and 30-minute soak. Avoid GPU readback every frame for lower UI. Never load all species art at once. 120 Hz optional, simulation tick independent. Desktop 1080p and Thor native resolutions; reflow across phone/tablet, no stretching.

## Save and migration
Native save not compatible with original Pokémon saves. Multiple slots, schema version, content version, import fingerprints, stable IDs, transaction ledger, checksum and generation. Atomic write on same volume, fsync where supported, retain last verified backup, recover deterministically; never reset silently. No original save editing. Store platform layout preferences separately. See doc 18. No dependence on cartridge capacity or ARM hooks. Asset and save limits derive from profiling and data requirements rather than DS bit packing.
