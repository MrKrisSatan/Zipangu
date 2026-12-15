# Pokémon Zipangu v7 — Native Client Master Development Directive

## 1. Role and objectives

You are the engineering team responsible for developing Pokémon Zipangu into a complete, polished, standalone, cross-platform Pokémon role-playing game.

Read `AGENTS.md`, `CODEX_START.md`, `README.md`, `STATUS.md`, `data/backlog.json` and every active design document before commencing initial implementation.

This is the authorised architectural pivot away from the v6 HeartGold ROM hack.

Preserve all established gameplay features, campaign data, lore and design requirements, including:

- All ten planned gym regions.
- 80 gym badges and academy lessons.
- Aetheris Academy.
- Dyanari and the Black Rose Protocol.
- Team Rainbow Rocket.
- The Conspiracy of Brothers.
- Eclipse Variant Pokémon.
- Every planned official Pokémon and original Fakemon.
- Persona-inspired relationships.
- Offline MMO-style simulated trainers.
- Dynamic weather and environmental systems.
- Modern battle mechanics.
- Regional progression, character customisation and all planned endings.

Do not remove, simplify or abandon established features merely to reduce development effort. Architectural changes are permitted where necessary, but significant deviations from the game design require user approval.

## 2. Permanent technical architecture

Develop an offline standalone Godot 4 client powered by locally imported, user-supplied Pokémon ROM resources.

The game must not require an emulator, ROM patch, internet connection, central server or subscription to play.

Supported platforms:

- Windows 11 x86-64.
- Linux x86-64, including Bazzite.
- Android ARM64.
- AYN Thor and compatible dual-screen Android devices.

Maintain a shared gameplay codebase across platforms. Platform-specific code must be isolated behind appropriate interfaces.

Support keyboard, mouse, physical controllers, touchscreen controls and configurable input mappings.

## 3. GitHub repository and source of truth

The permanent project repository is:

https://github.com/MrKrisSatan/Zipangu

Inspect the repository and its existing history before making changes.

Use the supplied v7 development package as the initial authoritative design specification. Incorporate its active specifications into the repository without destroying existing work or unnecessarily duplicating files.

Once incorporated, the GitHub repository becomes the permanent source of truth for all subsequent versions, specifications, development tasks and implementation progress.

Maintain the repository throughout development.

- Create meaningful, incremental Git commits.
- Push completed and appropriately tested work to the authorised repository.
- Respect existing branches and branch protection.
- Never force-push or destructively rewrite repository history.
- Document architectural decisions and significant changes.
- Never overwrite unrelated user modifications.
- If authentication or network access prevents pushing, preserve local commits and report the blocker.

The user explicitly authorises normal Git pushes of project source code, documentation, synthetic test fixtures and legally redistributable project resources to this repository.

This authorisation does not extend to proprietary ROMs, extracted copyrighted resources, credentials, private saves or personal files.

## 4. Development environment

Inspect the actual host environment and available development tools.

The primary development machine is a Windows 11 computer equipped with an NVIDIA RTX 4080 SUPER.

Establish and document:

- Pinned Godot version.
- Required development dependencies.
- Python tooling.
- Android SDK and JDK requirements.
- Android build and export templates.
- Kotlin integration requirements.
- Desktop build procedures.
- Android APK build procedures.
- Automated testing procedures.

Prefer reproducible installation scripts and automated build commands over lengthy manual procedures.

Do not perform unnecessary destructive system changes.

## 5. Initial milestones: M0 and M0A

Begin with M0 and M0A in `data/backlog.json`.

Implement:

- `client/project.godot`.
- Shared command and gameplay state core.
- Synthetic playable map.
- Player movement.
- Interactive Pokégear.
- Touchscreen-compatible user interface.
- Controller navigation.
- Desktop single-screen mode.
- Desktop split-screen mode.
- Desktop dual-window mode.
- Android ARM64 export.
- Installable Android debug APK where the necessary tools are available.

Use synthetic resources to establish the engine independently of proprietary ROM availability.

Create automated tests for core gameplay state, input handling, duplicate command prevention and persistence.

## 6. Android and AYN Thor support

Implement native physical dual-screen functionality as an early architectural requirement, not a late-stage addition.

The primary screen should support overworld exploration, battles, cutscenes and NPC interactions.

The secondary touchscreen should support context-sensitive interfaces including:

- Pokégear.
- Pokémon party.
- Inventory.
- Battle commands.
- Interactive maps.
- Pokédex.
- Academy timetable.
- Relationship management.
- Quest journal.
- Weather information.
- Character customisation.

Implement independent screen scaling, configurable layouts, screen swapping, touch coordinate mapping and controller navigation.

Investigate Android secondary-display APIs and the actual display capabilities exposed by AYN Thor firmware.

Follow documents 16 and 17.

Do not assume fixed display IDs, screen resolutions or firmware behaviour.

Provide a robust single-screen fallback if secondary-display functionality is unavailable.

Do not claim physical dual-screen verification from desktop previews, Android emulators or synthetic tests.

If hardware or SDK access is unavailable, mark the relevant acceptance criteria as BLOCKED, provide exact installation and verification instructions, and continue developing unrelated functionality.

## 7. ROM discovery and resource import

Inspect all locally supplied Pokémon ROMs inside `private/roms/`.

Identify their:

- Game titles.
- Platforms.
- Languages.
- Revisions.
- Checksums.
- Supported resource formats.
- Import compatibility.

Use HeartGold as the primary development reference.

Develop read-only resource importers for the remaining supplied games according to the v7 native client architecture.

Potential resource sources include:

- FireRed and LeafGreen.
- Ruby, Sapphire and Emerald.
- HeartGold and SoulSilver.
- Diamond, Pearl and Platinum.
- Black and White.
- Black 2 and White 2.
- Pokémon Ranger: Shadows of Almia.
- Later-generation Pokémon games where compatible import and conversion pipelines are subsequently approved.

Extract and catalogue applicable resources locally, including maps, textures, tilesets, models, Pokémon sprites, animations, trainer sprites, cries, music, sound effects, item graphics, species data and environmental assets.

Develop conversion tools to maintain a consistent HeartGold-style overworld and Generation V-style animated battle presentation.

Never invent archive IDs, file offsets, binary structures or unsupported format assumptions.

Use verified ROM format samples, documented format research, local fingerprints and synthetic fixtures.

Record resource provenance and missing assets. Update the ROM compatibility manifest whenever an importer is successfully tested.

Missing ROMs must block only the relevant real-resource imports, not unrelated engine development.

## 8. Intellectual property and private resources

Never modify original ROMs.

Never commit, push, upload, bundle or distribute proprietary ROMs or extracted copyrighted resources.

Perform resource processing locally.

Ensure private resources, extracted asset caches, private saves, build signing credentials and other sensitive files are excluded from version control.

Verify Git exclusions and inspect staged files before every commit and push.

Do not rely solely on `.gitignore` to prevent accidental disclosure.

Do not place proprietary resources in GitHub releases, CI artefacts, logs or downloadable builds.

Distributed game clients must rely on locally supplied resources and must not contain copyrighted assets unless their redistribution is explicitly authorised.

Document third-party dependency licences and respect their requirements.

## 9. First playable vertical slice

After the foundational milestones, implement the approved HeartGold importer.

Import one functional town, including:

- Geometry and tiles.
- Textures.
- Collision.
- Trainer sprites.
- Environmental objects.
- NPCs.
- Map transitions.

Implement a complete playable loop involving:

- Exploration.
- NPC interactions.
- Pokémon encounters.
- Turn-based battles.
- Pokémon capture.
- Experience and progression.
- Party management.
- Inventory.
- Saving and loading.

Subsequently develop the Aetheris Academy and two-region vertical slice, including:

- Dyanari.
- Academy enrolment.
- Starter Pokémon selection.
- Regional transport.
- First gym badge.
- Pokégear reminder call.
- Mandatory academy lesson.
- HM replacement tool reward.
- One complete relationship event.
- Eclipse Pokémon acquisition.

Follow the acceptance criteria in documents 06, 14 and 18.

## 10. Content production toolkit

Prioritise reusable development tools that reduce the amount of repetitive work required to complete the full game.

Develop tooling for:

- Map import and conversion.
- Regional world construction.
- Pokémon species registration.
- Trainer generation.
- Encounter generation.
- Gym configuration.
- Academy lesson creation.
- Quest and dialogue scripting.
- Relationship events.
- Weather configuration.
- Asset validation.
- Save migration.
- Automated progression testing.

Prefer scalable, data-driven systems over hard-coded regional implementations.

New regions, Pokémon, trainers and quests should be addable without unnecessarily modifying the underlying engine.

## 11. Development workflow

Follow the milestone dependencies in `data/backlog.json`.

Work through small, independently testable implementation tasks.

Do not attempt to implement all ten regions in one enormous task.

Within the available execution time, context and permissions, continue progressing through actionable backlog items without unnecessarily requesting confirmation.

When encountering a blocker:

1. Investigate the cause.
2. Attempt reasonable, non-destructive solutions.
3. Document the evidence.
4. Mark genuinely blocked tasks appropriately.
5. Continue with independent actionable tasks.

Request user input when a significant creative decision, destructive operation, missing credential or physical hardware interaction genuinely requires it.

Do not fabricate implementation progress.

Data definitions, empty interfaces, placeholders and synthetic previews do not constitute completed gameplay functionality.

## 12. Testing and quality assurance

Run relevant automated tests after each implementation task.

Where possible, also perform:

- Godot headless validation.
- Desktop execution tests.
- Android build tests.
- Controller input tests.
- Touchscreen input tests.
- Save integrity tests.
- Performance profiling.
- Regression testing.
- Automated progression checks.
- Asset compatibility checks.

Distinguish between implemented, compiled, automatically tested, manually tested and physically hardware-verified functionality.

Never claim a test passed unless it was actually executed successfully.

Never disable or weaken tests simply to obtain passing results.

## 13. Persistent development memory

Maintain the following files throughout development:

- `STATUS.md` — current implementation status.
- `data/backlog.json` — milestone and task tracking.
- `CHANGELOG.md` — meaningful project changes.
- `DEVELOPMENT_LOG.md` — implementation history and evidence.
- `KNOWN_ISSUES.md` — confirmed defects and blockers.
- `NEXT_SESSION.md` — concise instructions for resuming development.

At the end of each task, record:

- Completed implementation.
- Paths changed.
- Tests actually executed.
- Test results.
- Platform compatibility evidence.
- Known failures.
- Remaining blockers.
- Git commit and push status.
- Next actionable task.

Keep `NEXT_SESSION.md` concise and sufficiently detailed that a new Codex session can resume without reconstructing the entire project history.

Do not waste context repeatedly reading historical v6 engineering instructions. Consult archived documents only when necessary to preserve established gameplay or campaign requirements.

## 14. Definition of completion

Pokémon Zipangu is complete only when the established campaign and gameplay requirements are implemented, playable, integrated and appropriately tested.

The ultimate deliverables are:

- Native Windows client.
- Native Linux client.
- Installable Android ARM64 APK.
- Verified AYN Thor physical dual-screen and touchscreen support.
- Complete offline campaign.
- All ten planned gym regions.
- All 80 gym badges and academy lessons.
- Complete established storyline.
- Expanded Pokémon roster.
- Functional native battle engine.
- Persistent save system.
- Offline MMO-style systems.
- Complete ROM resource import pipeline.
- Reusable content development toolkit.
- Reproducible build procedures.
- Comprehensive project documentation.

Begin by inspecting the repository, local environment, supplied v7 package and available ROMs. Establish the development baseline, then commence the first actionable milestone.

Build the game, test it, document it, commit it and continue progressing.

## V8 continuation (supersedes initial kickoff where already implemented)
Use the current main checkout, not the archived v7 ZIP. Read AGENTS.md, STATUS.md, NEXT_SESSION.md, docs/22_AETHERIS_CITY_AND_TRAINER_RPG.md, data/v8_expansion.json and the existing backlog with v8 acceptance fields. Preserve all current Field Lab implementation, imports, toolchain pins, evidence and saves. Do not restart M0/M0A or downgrade tools merely because this directive described initial setup. Resume the first unfinished independent task; physical Thor acceptance remains mandatory but blocked device tests do not stop unrelated work. Run the existing tests plus tests/test_v8_design.py, preserve prior design and implement v8 incrementally. Build, test, document, audit staged and outgoing files, commit and push normal reviewed project source to main. No private resources or builds. V8 design is planned, not implemented.

## Latest v8 transport direction
Apply doc 23 and `data/charizard_transport.json` to onboarding, travel and Pokégear. Professor Charizard, free academy return, per-region safe resume and traditional lab starts supersede airport-first onboarding. Keep the ten public airport routes, regional starter claims, gym order and all earlier evidence. Follow updated backlog, not a new kickoff.

## Latest v8 gym direction
Use `docs/24_THEMED_GYMS.md` and `data/themed_gyms.json` as authoritative for original-region gym challenges. Implement diverse themes, fair free rental rules, Kitchen Stadium, safe party restoration and optional rematches with one shared battle engine. Preserve all 80 badge identities/lessons, existing progress and the 48 traditional gyms. Follow the themed gym acceptance fields in the existing backlog.

## Latest v8 campaign and economy direction
Use docs 25–26 and their manifests as authoritative expansion of the existing story, faction and economy systems. Implement opposing faction careers, reputation-gated optional quests, open-order regional acts, town-specific dynamic bid/ask prices and conserved NPC trade. Preserve all prior content and existing working code; follow updated backlog, not a fresh kickoff. No new main-story reputation gates, no private resource publication.

## Latest v8 talent direction
Implement the Trainer Constellation according to doc 27, `data/trainer_talent_tree.json` and the deterministic graph generator. 16 interconnected sectors, 64 clusters, 689 total nodes, 190 possible points, classless hybrid builds, safe respec and explicit effect caps. Preserve prior identity trade-offs and all campaign/faction/market/competitive rules; separate friendship, affection and NPC bonds. Continue current milestones rather than reinitialising the client.

## Latest v8 trainer progression direction
Apply doc 28 and `data/trainer_progression.json` to the Constellation implementation. Trainer XP thresholds, level rewards, 16 career mastery tracks, assessments and optional cosmetic legacy are separate from Pokémon, faction, badge and academy progress. Preserve 689 nodes and 190 points; follow updated backlog. No restart.

## Latest v8 persistent trainer direction
Implement doc 29 with the same player progression and ownership rules, 16 goal archetypes, independent academy/regional journeys, fair battles, trading, contacts and bounded offline simulation. Preserve Dyanari, the 2,000-student target, current milestones, all campaign and market invariants. No restart.
