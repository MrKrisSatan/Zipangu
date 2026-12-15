# Development log

## 15 December 2026 · M0 environment and source inventory
- Empty remote and unversioned kit. Located the current CODEX_START alongside the kit. Imported active docs, manifests, tests and schemas in 8e0a21e, confirmed main on origin. Historical files and reference image remain local. Git identity is project-local.
- Windows 11 x64, RTX 3060 as reported by CIM. Initial Python 3.12.14 validation and 45 unittests passed. No existing SDK or Godot on PATH. Verified official Godot ZIP, matching TPZ and Temurin against release digests. Initial staging on portable drive due to space. Active portable kit under ignored work on C after free space increased.
- tools/inventory.py with python -m tools.inventory streamed 17 local files to private/inventory.json. One candidate SHA-1 match. DS/GBA header offsets per [DS header](https://fileformats.org/code/firmware/nds/header/) and [GBA header](https://fileformats.org/code/firmware/gba/header/). Language is a hint. 3DS and Switch only filename labels and hashes. No extraction, compatibility promotion or private report in Git.
- Tool pins in toolchain.lock.json. Windows bootstrap in tools/portable.ps1. SDK licence accepted by user. No device in adb devices. Next step is Godot field integration.

## Field lab · M0 / M0A
- client/core, game, ui, platform, main, tests and export presets implement the single-store synthetic survey. Initial preloads failed as expected before implementation. First save checks failed because the JSON reader returned schema version as a float. Normalising validated integers fixed canonical hashes. Tests now cover 61 assertions, including reward replay, failed writes, future versions and cancelled gestures.
- Godot 4.8 Compatibility, Windows 11 RTX 3060. Native test command in docs/04. Automated window smoke passed in the editor runtime and embedded Windows debug executable with injected touch and controller events. Inspected the synthetic scene and adjusted light and faces. Linux debug export built. Linux execution remains BLOCKED.
- See worklog/M0.md for licensing. Next step is Android packaging and device acceptance.

## Android and input spike · M0A
- ce7ad12 field lab. Added native/android/ZipanguDisplay.kt, tools/stage_android.py, build.ps1 and audit_apk.py. Kotlin v2 host compiled into Gradle dataLib, runtime presentation selection and calibration, read-only picker probe. No physical evidence.
- Verified clean Windows PowerShell desktop tool bootstrap. C-drive SDK, Gradle and both optional native tools installed after portable drive unavailable. Gradle help passed. Initial Android export requested ETC2/ASTC, enabled and added original vector crest. ADB helper held the build wrapper open, fixed by waiting on exporter only. The engine still emits an editor settings diagnostic after export. Verified v2 signature, ABI, manifest, DEX plugin, ZIP integrity and asset list including byte comparison of the crest. Build passes on Windows PowerShell. No adb devices.
- A Windows landscape assertion intermittently failed after a queued layout. Wait for the next process frame and draw before checking bounds. Added per-check diagnostic, exported Windows rerun passed. See worklog for final hashes and timings.
- tools/headers.py and tests/test_headers.py add synthetic range, CRC and complement checks. All nine DS/GBA headers passed locally. No contents extracted or adapter approved. Later platforms hash only. Sources in docs/15. Next add professor and school uniform to the first-run lab.

## First-run flow and clothing · 15 December 2026
- fe2360e and ce7ad12 pushed to main. User specified a professor-led name and gender flow, academy uniform, earned and purchased clothing, and HeartGold art complemented with new transport assets. Updated docs 05/14 and data/customisation.json. The complete character creator, starter and story still require implementation.
- client/ui/arrival.gd draws an original professor portrait and collects a draft. The confirmed profile goes through core/state.gd and core/slot.gd. Added school uniform, survey jacket and Storm coat geometry in game/island.gd. Added Trainer outfit cycling and shop confirmation to ui/panel.gd. Added 25 native checks and expanded the graphical smoke with identity, layout bounds and frame timings.
- The changed outfit default exposed a host regression. tools/story_cosmetic_rules.py now distinguishes unlocked default items from the equipped outfit. Only outfit_none exposes separates. The original failing assertion and an added test both pass. Final host run passed 50 tests, Godot passed 86 checks. Reviewed intro, name entry, field and landscape renders. Windows export passed three further smoke runs. See worklog/M0A.md for build evidence.
- tools/linux.py --setup-only fetched and verified the Linux editor and extracted matching templates on Windows. Linux execution open. The README provides the per-machine tool commands.

## HeartGold artwork · 15 December 2026
- 97ede55 pushed. The user supplied a visual reference and prioritised real artwork. Advanced only the requested graphics slice while retaining the physical gate. See worklog/M0B.md and docs/21_FIELD_LAB.md.
- Added platform/heartgold.gd, game/garden.gd, tests/import_field.gd and tools/import_field.ps1. Updated registry, scanner, APK audit, Android host and view selection. Fixed alias palette handling in the independent check and tree occlusion in the client. Repeated import and inventory verified the field-only status. No proprietary file staged.
- Headless Godot 99 checks, final 51 Python tests, design validation and exported Windows field smoke passed. Android signed APK and Linux compiled. Physical Android, stock Thor and native Linux execution remain blocked. Next validate device presentation and field importer, then one complete verified town.

## Handoff
- 91a2810 pushed and matched origin/main. This is the field graphics code revision used by the debug builds. Final packaging compared SHA-256 on each copy. APK v2 verification, DEX plugin, source allowlist and Windows runtime checks passed. The Windows, Linux and Android files stay local, alongside engine notices generated via Godot. Public evidence is in worklog/M0A.md and M0B.md.
- No physical device connected. See docs/21_FIELD_LAB.md and NEXT_SESSION.md for checks and independent work. The status and evidence commit follows the implementation on main. Confirm publication with git status -sb and git ls-remote origin refs/heads/main.
