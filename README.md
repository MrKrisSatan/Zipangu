# Pokémon Zipangu v7 | Native Client / Celestial Academy
14 December 2026 • Codex development package, not a finished game or APK.

## Portable tools on Windows 11 x64

Clone this repository, then run the following in PowerShell at the repository root.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\portable.ps1 -Android
```

Omit `-Android` for desktop only. This opens the Godot editor. Press F6 on main.tscn or F5 to run the development scene. Use `-SetupOnly` to install without opening the editor. `-NativeTools` also installs NDK and CMake for native builds. Requires Git for cloning, Windows curl and tar, and internet for initial tool downloads. Review Android terms on each machine. Everything installs inside ignored work/. Keep the checkout in a short writable path. No administrator rights needed.

[Installer](tools/portable.ps1) · [Version and checksum pins](toolchain.lock.json) · [Godot builds](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable) · [JDK](https://adoptium.net/) · [Android tools](https://developer.android.com/studio#command-tools) · [Python](https://www.python.org/downloads/release/python-31210/)

The repository provides the scripts. Large third-party tool archives download directly from their publishers. No SDK licence files, game data or signing keys transfer between computers. See [status](STATUS.md) for actual verification.

## Authority
V7 replaces the ROM-patching implementation, not the game design. V6 academy rules (doc 14) override conflicting earlier onboarding and class rules. Docs 10–13 override superseded story and capture details. Ten gym regions, Aetheris hub, 80 badges/classes, eleven starter claims, all ten seals, three endings, Dyanari and Mew, Eclipse forms, customisation, weather, living world and the entire official roster remain required. No Unova campaign is silently added: Black/White-family assets may be imported, but extra regions need approval. Historical v6 technical material stays local under `history/` and is not an instruction source.

## Package map
- docs 01–03, 07, 09–14: retained campaign and gameplay design.
- docs 04–06, 08: replacement native architecture, data pipeline, milestones and sources.
- docs 15–20: ROM ingestion, Android/Thor, UX, state/battle architecture, content production and Codex workflow.
- data: preserved campaign manifests plus native platform, import, UI, and release gates.
- schemas: portable source formats, new import and command contracts.
- tools/tests: existing rules plus executable host references for source identification, layout, touch mapping, command gating and atomic save.
- reference: original user concept map, private reference only.

No proprietary ROMs, extracted assets, third-party code, APK, game executable or verified Godot project are supplied. The new native technical specifications and host tests are the development scaffold. Missing data and proof are explicitly tracked. All proposed defaults remain reviewable.

