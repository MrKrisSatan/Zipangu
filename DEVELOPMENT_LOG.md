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

## 15 December 2026 · v8 continuation

Fast-forwarded 28 commits to 75112d4. Reviewed v8 entry points, backlog, docs 22–24, manifests and acceptance tests. The repository listed one main branch, no outstanding issues or pull requests and no releases. No ZIP restored. Desktop source 50dc6c2 adds the bounded New Bark grid and reversible study. 8d239d0 adds the Academy desk, tracked journal and save upgrade. Both pushed normally to main, with the remote tip verified at 8d239d0. File-level changes and limitations are in [M0B](worklog/M0B.md), [M1](worklog/M1.md) and [known issues](KNOWN_ISSUES.md).

- Ran `powershell -NoProfile -ExecutionPolicy Bypass -File tools/import_field.ps1`. Both local caches verified. Real data remained local. The client validation checks the unchanged source hash.
- Ran `powershell -NoProfile -ExecutionPolicy Bypass -File tools/build.ps1 -Android`. Manifest validation, 59 Python tests, 181 Godot assertions, Windows editor and exported synthetic play passed. Windows and Linux x64 debug builds and Android ARM64 export succeeded. APK v2 signature, plugin, ABI, asset and permission checks passed. The known Godot Android EditorSettings shutdown diagnostic remains visible. No ADB device was available. Physical Thor, phone, controllers and Bazzite remain blocked.
- Ran `build/Zipangu.console.exe --quit-after 200 -- --smoke --field-smoke --town-smoke`. Exported Windows client verified 101 field images, the movement study, enrolment and the wind journal. 60 garden frames measured 16.668 ms median and 16.724 ms p95. Short development sample only. Local logs include work/v8-build.log, work/export.log and work/v8-field.log.
- Ran staged and outgoing tree audits with `python tools/audit_index.py` and `python tools/audit_index.py --push`. Local delivery copies matched the following SHA-256 values. Builds, source material, caches, player files, signing data and previews remain outside Git.

| Local debug build at 8d239d0 | SHA-256 |
| --- | --- |
| Zipangu.exe | F39F5C3D5901C40CAA3C5B4901322A0208D68DA96037EBA084C0C59F2718CB80 |
| Zipangu.x86_64 | 3D192883724A6B19A778FD8420E616E8E57022A9BF07C81988F098C85FAE82B7 |
| zipangu-debug.apk | 3A9D41085B8EF6D08D0921CDFC4050E13802B41E6613450D8F95CFE44CEC93E1 |

Next independent tasks are the single New Bark model and material reader, the first walkable Aetheris district links and device testing when connected. No full town, campaign or physical verification claimed.

## 15 December 2026 · Native terrain and Aetheris walking routes

Resumed clean main at 7bf4a74. Reviewed staged files and ran `python tools/audit_index.py` before each commit, then `python tools/audit_index.py --push` on the outgoing trees. Pushed terrain e278d77 and courtyards 4649a2c normally. Confirmed origin/main and HEAD matched 4649a2c before this evidence update. No private caches, original assets, keys or builds were included.

- [M0B](worklog/M0B.md) covers client/platform/land_model.gd, heartgold.gd, town.gd, the local cache, camera and garden. Ran the pinned Godot 4.8 console with `--headless --path client --script res://tests/import_field.gd -- <local-source>` twice. Both runs verified the grid, 18 model surfaces and 101 field images. Independently checked the mesh and texture digest. The analysis helper initially used a stale file handle and table size. Corrected that before comparing the outputs.
- [M1](worklog/M1.md) covers client/core/city.gd, state, slot, client/game/promenade.gd, panel, main, Kotlin summaries, tests and checkpoint upgrades. Initial host contract failed until city.gd was added. Local visual checks caught runway trees and cropped exits. Revised the apron, terminal, aircraft and camera framing.
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/build.ps1 -Android` passed manifest validation, 60 host tests, 321 native checks, synthetic Windows client and export smokes, all three builds, APK v2 signature, ABI, permissions, plugin and asset checks. The existing Godot EditorSettings shutdown diagnostic remains. `build/Zipangu.console.exe --quit-after 200 -- --smoke --field-smoke --town-smoke` passed against the private caches. The short 60-frame garden sample was 16.666 ms median and 16.722 ms p95. No sustained profiling. See local work/v8-city-build.log and work/v8-city-field.log.
- ADB listed no device. Linux execution, Bazzite, physical controllers, Android and Thor verification remain blocked. All top-level milestones remain planned. Local copies matched these SHA-256 values.

| Debug build at 4649a2c | SHA-256 |
| --- | --- |
| Zipangu.exe | 70FF80704A83205ED73903C7120108ABBAA51B0E69E7E8DF5C817B7537493E59 |
| Zipangu.x86_64 | 9F0673F17AD1193893B131E7DA57D7D9AE7FB78D679AA7F8B3C5C4B1EA729740 |
| zipangu-debug.apk | DA35782218EBAA0AA0F2762D8B08E876A2F71204B330D587B7EC732CBBE703A1 |

Next verify one New Bark building placement and model. Continue the party and battle foundation before enabling hospital, stadium or regional travel services.

## 15 December 2026 · New Bark exteriors and first practical

- Reviewed and pushed f2a6a0c and 3950889. Verified origin/main at 3950889 after the outgoing source audit passed for 162 distinct UTF-8 blobs across three trees. Private assets and builds stay local.
- [M0B](worklog/M0B.md) records source verification, the independent mesh comparison, its correction and the follower bank cross-check. Ran the pinned Godot console with `--headless --path client --script res://tests/import_field.gd -- <local-source>` twice. Re-import for older caches. The Windows export loaded 18 terrain surfaces, eight building and door instances and 133 field images. Nine other placement records remain unrendered.
- [M1](worklog/M1.md) covers the starter, field-4 recovery, Dyanari encounter, UI, Android controls and Centre. Fixed an initial Godot type inference error on the Party panel. Reviewed private starter and battle previews locally. No exact mid-match resume or regional travel yet.
- `powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build.ps1 -Android` passed validation, 61 Python tests, 386 Godot checks, synthetic Windows smokes and three debug exports. Android emitted the existing EditorSettings diagnostic for shutdown_adb_on_exit at shutdown. The APK passed v2 signature, architecture, permission, plugin and asset checks. See local work/v8-trial-build.log.
- `build/Zipangu.console.exe --quit-after 200 -- --smoke --field-smoke --town-smoke` passed on Windows with the private caches, including touch simulation, changing layouts, a Pikachu victory and recovery. The 60-frame garden sample measured 16.673 ms median and 16.717 ms p95. See work/v8-trial-field.log. Sustained performance remains unmeasured.
- `adb devices` listed no device. Android single screen, stock Thor dual screen, physical controller and Bazzite/Linux runtime tests remain blocked. All top-level milestones remain planned. Verified local build copies against the hashes below.

| Debug build at 3950889 | SHA-256 |
| --- | --- |
| Zipangu.exe | 51F660EF033D3BE26DD710C148AE69BB5A3F42D09CA8FCFCE6718D1733B57DC6 |
| Zipangu.x86_64 | 47915AAD4430D49EA6B7B59C030BD613E071FB315CAA31A913A0F96C92ACC44C |
| zipangu-debug.apk | 986E896A40BA7B7F5B7590E1478DC2A3984E2CC9C7E556D8FB880E1BA9D6AD14 |

## 15 December 2026 · Atlas trips, headwear, training and Thor

Fetched all advertised refs and fast-forwarded to 578d974, preserving work in progress. The 47 incoming commits added docs 25–29, six data files, the talent reference, tests and updated instructions. Reviewed the repository tree and the GitHub lists for releases, issues, pull requests and workflows. The three delegated areas were maps, partner and trainer systems, and local graphics with service screens and market rules. Shared command handling, travel, save transactions, device work, new panels, tests and integration stayed in the main checkout.

- ffca0ea adds 56 private local frames. 6821058 adds three headwear variants, the roster model and native checks. See [import notes](worklog/M0B.md).
- 665fcf2 integrates [field studies](worklog/M1.md). Ran `powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build.ps1 -Android` on Windows. Validation and 77 Python tests passed. Godot passed 516 main checks, 321 roster, 232 headwear, 160 training and 261 market checks. Synthetic editor and Windows export runs passed. `build/Zipangu.console.exe --quit-after 230 -- --smoke --field-smoke --town-smoke` passed with the local caches. The 60-frame garden sample measured 16.668 ms median and 16.741 ms p95. See local work/v8-flights-build.log and work/v8-flights-export.log.
- c1c6392 fixes [Thor presentation](worklog/M0A.md). Re-staged Kotlin via `python tools/stage_android.py <pinned-templates>` and ran the pinned console with `--headless --path client --export-debug "Android Debug" ../build/zipangu-debug.apk`. Final APK passed apksigner v2, aapt ABI, permission, plugin and `python tools/audit_apk.py build/zipangu-debug.apk` checks. The existing Godot shutdown_adb_on_exit diagnostic remains after a successful export. See work/thor-build.log. Rechecked the lower panel after the final in-place installation.
- Verified the local delivery copies by SHA-256. Windows and Linux were built before the Android-only changes. No binaries, captures, private caches or checkpoints included in source. Linux execution, real controller and finger input, sustained profiling, other Android devices and remaining gameplay milestones stay open.

| Local debug build | SHA-256 |
| --- | --- |
| Zipangu.exe | 36A9FCF6213744DFA1A16E4BF8F60B41399C6011F16F8912C153F377C23DEB2C |
| Zipangu.x86_64 | 8A51D194EF92FE922333EE65DD85CA434089A250973DDF4C44AEC333C0C8D8B7 |
| zipangu-debug.apk | 662BB611CC0EAED1D421ADCCE34E63185385D9F39F1D6FF8995C8A2B4C5C4F39 |

## 16 December 2026 · Aetheris residences and first gyms

New registrations begin in the appropriate private dorm bedroom. Expanded the connected city with 28 streets and 142 additional interiors. Added a free tram, decorations, shopping, PC services, rental practice, two capture routes, Pewter and Violet challenges, Aster’s call and two return lessons. Fixed Sora’s appearance, player turning and the character choices. See [M1](worklog/M1.md) for save versions, verification results, checksums and outstanding scope. The latest Thor installation remains unverified because the device was absent.
