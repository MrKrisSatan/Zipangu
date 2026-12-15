# M0A · 15 December 2026

## Evidence from Windows 11 x64, RTX 3060, Godot 4.8 Compatibility

- The Windows portable setup was tested in a new scratch folder with Windows PowerShell. Official Python, editor and TPZ downloads passed SHA-256 checks. The active local kit includes the Android components and optional NDK and CMake. The Gradle template overlay was compiled. Linux installer download and extraction checked with `python tools/linux.py --setup-only`. No Linux execution.
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/build.ps1 -Android` exited zero. At export 50 host tests passed. A subsequent registry test brought the final run to 51. `python tools/validate.py`, `python -m unittest discover -s tests` and `godot --headless --path client --script res://tests/run_all.gd` passed, including 99 native assertions. No ROM required by the default suite.
- `godot --path client --quit-after 180 -- --smoke` and the embedded Windows debug executable tested introduction, all four desktop layouts, swap, close, control bounds, injected touch, controller and walking. The lab smoke never writes player progress. A stale frame after a layout transition caused a prior intermittent test failure. Synchronised with the drawing frame and reran, including three consecutive successful exported tests after the intro was added. Final export with synthetic renderer sampled 16.663 ms median and 16.717 ms p95 over 60 frames after ten warmup frames. The separate local run with `build/Zipangu.console.exe --quit-after 180 -- --smoke --field-smoke` loaded 101 cached images and passed. No soak claim.
- Reviewed Windows and Linux export logs. No original artwork, private inputs, cache or signing material in the project assets. Android v2 signing verified by apksigner. AAPT reported only arm64-v8a, package org.zipangu.fieldlab, minimum API 30 and target 36. Verified the v2 registration and compiled DEX class, no internet or external storage permission, ZIP integrity and the project asset allowlist. The only shutdown diagnostic is recorded in KNOWN_ISSUES.md.
- Android architecture uses [DisplayManager](https://developer.android.com/reference/android/hardware/display/DisplayManager), [Presentation](https://developer.android.com/reference/android/app/Presentation) and [document access](https://developer.android.com/training/data-storage/shared/documents-files). [Community reports](https://github.com/azahar-emu/azahar/issues/2727) describe differing firmware behaviour. No fixed Thor ID or resolution was assumed. The stock firmware question requires an actual device. The Kotlin plugin in native/android is compiled into the ignored Godot 4.8 Gradle template by tools/stage_android.py and receives detached snapshots. UI actions return through one game-thread store.
- Local logs under work include verified.log, smoke.log, native.log, windows.log, linux.log, android.log, android.log.err, export.log and field-export.log. These contain machine-local details and are excluded. All public status records are summaries.

## Final local SHA-256

| File | SHA-256 |
| --- | --- |
| Zipangu.exe | B461638F3111788C407DA77C8A74368E0E3F4DA93DA8393FDA622DF7520B4648 |
| Zipangu.x86_64 | BF9E51F2ABAA424343A028E18E7991F6F34DAA6056D854A48B604724981A7E69 |
| zipangu-debug.apk | 868B37CC2B1317F3ABF660DB66C2DF357E4F3587617F8788FFDA4C7933392E5E |

Debug output hashes identify these files only. New builds may have different hashes due to timestamps or local signing. No release or private media was uploaded.
