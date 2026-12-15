# v7 status and handoff — 14 December 2026
User authorised standalone client pivot with native Android, dual screens and touchscreen. Original v6 data and campaign retained. New technical documents, contracts and host reference tests are supplied. No Godot project, Android plugin, APK, physical device test, ROM import, proprietary assets or playable game exists in this package. All milestones planned; see KIT_TEST_RESULTS.txt for actual host checks only. Old status archived in history/v6.

## Risk register
Critical: secondary display attach/touch/focus varies by Android firmware; prove on Thor M0A, fallback, do not claim physical support until tested. Critical: lawful source and revision compatibility, extraction and art conversion; no local ROM supplied. High: modern roster art completeness and battle parity; inventory and tests. High: large ten-region campaign and 80 lessons; tooling and incremental slices. High: Android import disk/memory/thermal and process death; bounded I/O and atomic save. High: cross-device save and duplicate commands; one authority and transaction tests. High: distribution rights; keep all private inputs/cache local. Proposed Godot/GDScript/Kotlin architecture and API level/performance budgets are engineering defaults, not verified implementation.

## Log template
Date / milestone / commit / command / actual result / evidence path / failure / blocker / next task. Mark `planned`, `data_ready`, `compiled`, `client_verified`, `device_verified`, `release_verified` distinctly. No milestone marked complete.

Host checks: 45 tests passed; original campaign data/reference preservation audit passed. See KIT_TEST_RESULTS.txt.
