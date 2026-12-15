# Pokémon Zipangu v8 | Native Client / Celestial Academy
The first playable build is **Field Lab**, an offline prototype with optional locally imported HeartGold field graphics. Meet the professor, enter your name and gender, and start in the Aetheris garden wearing your school uniform. Choose a house, background and career goal at enrolment, or defer the decision to the Academy tab. Talk to Sora, survey the three gold wind gauges and return for a jacket. Walk north to the striped awning to buy a Storm coat. Use Trainer to change clothes. Walk south out of the garden into Celestial Park. Follow the gold arrows or open Map to explore the linked courtyards, Founders’ Hall and airport. Enrol and visit Founders’ Hall to choose Eevee, Pikachu or Riolu. Challenge Dyanari at Celestial Stadium and recover at the Pokémon Centre. Outfits now include a matching cap, hat or hood. Meet Professor Aster at Celestial Park after the practical. Fly to Pallet Town or New Bark Town, enrol at either lab and use the PC through Party. Try the Pallet market through Bag and the first friendship talents through Trainer → Progress. See the [playing guide](docs/21_FIELD_LAB.md#flying-with-atlas). The full campaign and a complete imported town remain in development.

## Portable tools on Windows 11 x64

Clone this repository, then run the following in PowerShell at the repository root.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\portable.ps1 -Android
```

Omit `-Android` for desktop only. This opens the Godot editor. Press F6 on main.tscn or F5 to run the development scene. Use `-SetupOnly` to install without opening the editor. `-NativeTools` also installs NDK and CMake for native builds. Requires Git for cloning, Windows curl and tar, and internet for initial tool downloads. Review Android terms on each machine. Everything installs inside ignored work/. Keep the checkout in a short writable path. No administrator rights needed.

[Installer](tools/portable.ps1) · [Version and checksum pins](toolchain.lock.json) · [Godot builds](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable) · [JDK](https://adoptium.net/) · [Android tools](https://developer.android.com/studio#command-tools) · [Python](https://www.python.org/downloads/release/python-31210/)

The repository provides the scripts. Large third-party tool archives download directly from their publishers. No SDK licence files, game data or signing keys transfer between computers. See [status](STATUS.md) for actual verification.

## Use your HeartGold graphics

For the verified US English revision 0 only, place your own dump in `private/roms` and run the command below. Restart the client after import. Repeat the import to update older caches. This verifies 101 field images, 88 partner, rival and flight frames, the New Bark movement grid, textured 3D terrain and six building and door models in separate private caches. In the garden, try Map → New Bark after importing. It never modifies the ROM. Use [the device guide](docs/21_FIELD_LAB.md) for Android and Linux. Other revisions and game families remain unsupported. With no valid cache the lab falls back to synthetic geometry.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\import_field.ps1
```

## Build and play

On Windows use the following after cloning. This checks the manifests, runs the Python and Godot tests and builds the three debug clients. Omit `-Android` for desktop only. Use `-TestsOnly` for the headless tests.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build.ps1 -Android
```

Run `build/Zipangu.exe` on Windows. On Linux x64 use `python3 tools/linux.py` with Python 3.10+ and curl, then `./build/Zipangu.x86_64`. For Android use the [install and Thor test guide](docs/21_FIELD_LAB.md). Builds, private assets and credentials stay off GitHub.

[Controls and troubleshooting](docs/21_FIELD_LAB.md) · [Windows and Android evidence](worklog/M0A.md) · [Resume development](NEXT_SESSION.md)

## Authority
V7 replaces the ROM-patching implementation, not the game design. V6 academy rules (doc 14) override conflicting earlier onboarding and class rules. Docs 10–13 override superseded story and capture details. Ten gym regions, Aetheris hub, 80 badges/classes, eleven starter claims, all ten seals, three endings, Dyanari and Mew, Eclipse forms, customisation, weather, living world and the entire official roster remain required. No Unova campaign is silently added: Black/White-family assets may be imported, but extra regions need approval. Historical v6 technical material stays local under `history/` and is not an instruction source.

## Package map
- docs 01–03, 07, 09–14: retained campaign and gameplay design.
- docs 04–06, 08: replacement native architecture, data pipeline, milestones and sources.
- docs 15–20: ROM ingestion, Android/Thor, UX, state/battle architecture, content production and Codex workflow.
- data: preserved campaign manifests plus native platform, import, UI, and release gates.
- schemas: portable source formats, new import and command contracts.
- tools/tests: existing rules plus executable host references for source identification, layout, touch mapping, command gating and atomic save.
- Local reference material and historical engineering files stay outside Git.

Normal development uses the synthetic lab. The intended campaign requires a verified local source. Keep dumps under private/roms locally. Run `python -m tools.inventory` from the root to create the private scan. See [verified field graphics and grid](worklog/M0B.md). The original town, campaigns and other game formats remain open.

## V8 — Aetheris City and Trainer RPG expansion
The approved design now includes a city-scale floating academy, four Mythical Pokémon houses with trade-offs, trainer backgrounds and specialisations, and expanded offline life, ecology, investigations and endgame systems. See [v8 design](docs/22_AETHERIS_CITY_AND_TRAINER_RPG.md) and [backlog](data/backlog.json). The [Field Lab guide](docs/21_FIELD_LAB.md) covers the playable enrolment and Sora journal. Initial outdoor routes are walkable. Full district construction, careers and simulation remain planned.

### Professor's Charizard travel (planned)
See [doc 23](docs/23_CHARIZARD_TRANSPORT.md): lab-first departure to any region, free Pokégear transport back to Aetheris and safe regional resume. The public airport remains separate. No new client verification claimed.

### Themed original-region gyms (planned)
[Doc 24](docs/24_THEMED_GYMS.md) defines 32 cross-type themed gym challenges including Kitchen Stadium, with a shared rental/rules system and optional rematches. All 80 badges and mandatory classes remain; the other 48 gyms retain their established identities.

### Regional stories, faction careers and dynamic markets (planned)
[Doc 25](docs/25_CAMPAIGN_AND_FACTIONS.md) expands the ten campaigns and academy, with opposed faction allegiance, reputation and optional quest branches. [Doc 26](docs/26_DYNAMIC_TOWN_ECONOMY.md) specifies dynamic town-by-town buy/sell prices, NPC demand, shipments and trading opportunities. Existing seals, endings, badges and lessons remain.

### Trainer Constellation (planned)
[Doc 27](docs/27_TRAINER_TALENT_TREE.md) defines a 689-node interconnected trainer talent tree spanning 16 specialisations. The compact manifest and reference graph generator support deterministic paths, cap-aware modifiers, affection perks, and classless hybrid builds. Runtime implementation follows the existing backlog.

### Trainer progression and mastery (planned)
[Doc 28](docs/28_TRAINER_PROGRESSION.md) expands the Constellation with separate trainer levels, milestone rewards, vocational mastery, assessments, and cosmetic legacy. The existing 190-point budget and all campaign requirements remain.

### Persistent AI trainers (planned)
[Doc 29](docs/29_PERSISTENT_AI_TRAINERS.md) defines 2,000 persistent academy students with independent journeys, trainer XP, talents, careers, actual Pokémon collections, trading and academy returns. Offline bounded simulation and player narrative protections remain mandatory.
