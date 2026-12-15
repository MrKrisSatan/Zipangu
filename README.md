# Pokémon Zipangu v7 | Native Client / Celestial Academy
14 December 2026 • Codex development package, not a finished game or APK.

## Start here
1. Extract into a **new** local Git repository. Do not overlay v6 or hg-engine. Read `AGENTS.md`, `CODEX_START.md`, `STATUS.md` and `docs/04_ENGINE_BUILD.md`.
2. Install Git, Python 3.10+ and a pinned stable Godot 4 editor/export templates (exact patch pinned by Codex at M0). For Android install the matching JDK/SDK/Gradle/NDK only as required by official export/plugin docs. Windows 11 and Bazzite are first-class development targets.
3. Run `python tools/validate.py`, `python -m unittest discover -s tests -v`. These validate design and portable reference contracts, not actual gameplay.
4. Put lawfully usable ROM dumps in `private/roms/` locally, never commit them. Run `python tools/preflight.py private/roms/heartgold.nds` to identify the original v6 fingerprint or report an unverified file. Import support is not implemented yet. See docs 15 and 16.
5. Open this directory in Codex, paste `CODEX_START.md`. First deliver synthetic native prototype and physical Thor display spike; then read-only HeartGold asset importer, one real local town, battle and save. Start with small independently tested tasks, preserve the log between sessions.
6. Native Android APK required; no emulator, streaming, internet, root or companion application required. Dual physical displays are a release gate on the target Thor firmware, not merely a split-screen screenshot. Every feature also works on a single touchscreen or controller.

## Authority
V7 replaces the ROM-patching implementation, not the game design. V6 academy rules (doc 14) override conflicting earlier onboarding and class rules. Docs 10–13 override superseded story and capture details. Ten gym regions, Aetheris hub, 80 badges/classes, eleven starter claims, all ten seals, three endings, Dyanari and Mew, Eclipse forms, customisation, weather, living world and the entire official roster remain required. No Unova campaign is silently added: Black/White-family assets may be imported, but extra regions need approval. Historical v6 technical material is under `history/` and is not an instruction source.

## Package map
- docs 01–03, 07, 09–14: retained campaign and gameplay design.
- docs 04–06, 08: replacement native architecture, data pipeline, milestones and sources.
- docs 15–20: ROM ingestion, Android/Thor, UX, state/battle architecture, content production and Codex workflow.
- data: preserved campaign manifests plus native platform, import, UI, and release gates.
- schemas: portable source formats, new import and command contracts.
- tools/tests: existing rules plus executable host references for source identification, layout, touch mapping, command gating and atomic save.
- reference: original user concept map, private reference only.

No proprietary ROMs, extracted assets, third-party code, APK, game executable or verified Godot project are supplied. The new native technical specifications and host tests are the development scaffold. Missing data and proof are explicitly tracked. All proposed defaults remain reviewable.
