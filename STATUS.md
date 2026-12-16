# Zipangu v8 · 16 December 2026

[Field Lab](docs/21_FIELD_LAB.md) is a playable development build. The Windows export ran with the private HeartGold field cache and also in a synthetic-only test. The source checkout contains no original ROM graphics. The first academy battle is playable. A complete imported town and the campaign remain in development.

| Gate | Evidence | Open work |
| --- | --- | --- |
| M0 | Portable pinned toolchain, Windows client_verified, synthetic tests and export checks | Final upstream dependency notices and release licence audit |
| M0A | Windows four layouts client_verified. Linux and Android ARM64 compiled. Android plugin and picker packaged. An AYN Thor ran separate field and Pokégear displays, the local cache and ADB touch navigation | Remaining Thor acceptance, Android phone, physical controls and Bazzite testing. Native panel feature parity and physical roles remain open |
| M0B | hg-field-v1 client_verified on Windows, 101 field images, 32 orientation, 56 regional and 72 expedition follower frames. Private library scan complete. New Bark outdoor grid, textured ground mesh, four static exteriors with doors and isolated walking study client_verified on Windows | One exact edition only. Full town, collision detail, interiors, warps, audio and other games pending |
| M1 | First-run interaction, one clothing reward, a purchase, enrolment choices, Sora’s journal, 14 district links plus garden and hall, field-3 upgrades, one partner, field-4 saves, Dyanari’s practical, rematches and Centre recovery tested on Windows. Matching hats, two lab grounds, free Atlas trips, regional claims, PC, field-5 saves, Pallet market and invoice, trainer level 2 and five friendship paths, wild capture, both first gyms, two lessons, fields 6–7, dorm start, 28 streets, 142 interiors, tram and rental battles tested on Windows | Full battle rules, remaining regional routes, field tool use, market simulation, population and bonds pending |
| M2–M9 | Design and host reference contracts | All campaign, asset, mechanics, scale and release gates remain open |

Milestone rows retain planned status until their full native acceptance criteria pass. Progress and blockers are under progress in data/backlog.json. No full device or release gate has passed. Latest evidence is in worklog/M0.md, M0A.md, M0B.md and M1.md. See KNOWN_ISSUES.md for release risks and NEXT_SESSION.md for resumption.

New trainers enter their dorm rooms in school uniform. Existing slots keep their last location. Professor Aster, the survey and starting funds are development defaults. The academy starter replaces the survey companion in local graphics mode. The new field draws locally decoded artwork on a pixel grid. The original synthetic orthographic 3D renderer remains available. Additional buildings, camera calibration and regional assets including airports and rail stations require separate authoring and verification.

## V8 scope update (15 December 2026)
User-approved design expansion added in [doc 22](docs/22_AETHERIS_CITY_AND_TRAINER_RPG.md) and backlog acceptance fields. Windows Field Lab now has house, background and career goal selection, a save upgrade and a one-time social entry. See [M1 evidence](worklog/M1.md). The first connected district courtyards, airport and public hall are playable. Full city, traits, qualifications and campaign implementation remain planned. The new lab grounds are original playable areas, separate from the isolated New Bark import study.

## V8 transport amendment
Professor Charizard travel and lab-first arrival design added in doc 23; manifest and design checks supplied. Implementation, map authoring, save recovery and native/device tests remain planned. Existing Field Lab evidence unchanged.

## V8 themed gym amendment
All 32 original-region gym themes recorded in doc 24 and themed gym manifest. Existing gym and academy manifests preserved. Design tests supplied; new venue, rental and battle mechanics remain planned. No new native/device verification claimed.

## V8 campaign, factions and dynamic town economy amendment
Docs 25–26 and three machine-readable manifests add 50 regional acts, five academy acts, 68 faction questline outlines, four careers, allegiance/reputation rules and dynamic buying/selling across towns. Design/reference tests supplied. Full authored scripts, faction runtime, markets, logistics and native verification remain planned; existing evidence and progress unchanged.

## V8 Trainer Constellation amendment
Doc 27, compact talent manifest, deterministic graph generator and host design test source added. Planned 689-node interconnected tree, 16 sectors, 64 clusters, 16 keystones, 190 maximum points. Runtime trainer XP, modifier handlers, battle affection and interactive app remain planned. Existing native and device evidence unchanged.

## V8 trainer progression amendment
Doc 28 and trainer progression manifest define a level 1–100 curve, 21 milestones including orientation, 16 vocational mastery tracks and cosmetic post-cap legacy. Design/reference test source added. New runtime XP, awards, assessment, mastery and UI remain planned; no new native/device verification claimed.

## V8 persistent AI trainers amendment
Doc 29, persistent trainer manifest and design test source add independent trainer progression, 16 goal archetypes, periodic academy return, real roster battles and atomic trade. Full runtime scheduler, ownership, population and device stress tests remain planned; existing evidence unchanged.
