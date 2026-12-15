# Zipangu v7 · 15 December 2026

[Field Lab](docs/21_FIELD_LAB.md) is a playable development build. The Windows export ran with the private HeartGold field cache and also in a synthetic-only test. The source checkout contains no original ROM graphics. There is no finished town, battle or campaign yet.

| Gate | Evidence | Open work |
| --- | --- | --- |
| M0 | Portable pinned toolchain, Windows client_verified, synthetic tests and export checks | Final upstream dependency notices and release licence audit |
| M0A | Windows four layouts client_verified. Linux and Android ARM64 compiled. Android plugin and picker packaged | BLOCKED on stock Thor, Android phone, physical controls and Bazzite testing. Native panel feature parity and physical roles remain open |
| M0B | hg-field-v1 client_verified on Windows, 101 textures and frames. Private library scan complete | One exact edition only. Original town, collisions, interiors, warps, audio and other games pending |
| M1 | First-run interaction, one clothing reward and one purchase tested in the lab | Starter, Dyanari, battle, capture, academy, enrolment, transport, badge, call, lesson and bond acceptance pending |
| M2–M9 | Design and host reference contracts | All campaign, asset, mechanics, scale and release gates remain open |

Milestone rows retain planned status until their full native acceptance criteria pass. Progress and blockers are under progress in data/backlog.json. There are no device_verified or release_verified claims. Latest evidence is in worklog/M0.md, M0A.md and M0B.md. See KNOWN_ISSUES.md for release risks and NEXT_SESSION.md for resumption.

The player enters the grounds in a school uniform. Professor Aster, the survey, the companion and starting funds are development defaults. The actual game still requires the approved academy starter and story. The new field draws locally decoded artwork on a pixel grid. The original synthetic orthographic 3D renderer remains available. Imported town models, camera calibration and regional assets including airports and rail stations require separate authoring and verification.
