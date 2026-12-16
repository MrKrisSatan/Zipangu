# Resume Zipangu

1. Read AGENTS.md, STATUS.md, data/backlog.json, the active v7 docs and the latest changes. Main contains the native spike and local graphics import. See worklog/M0A.md and M0B.md.
2. Run `powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build.ps1 -TestsOnly`. Latest runs passed 77 host tests, 24,925 native checks across nine suites and the Windows synthetic, field and town study smokes. The active tools are repo-local on C. No D drive needed.
3. Follow docs/21_FIELD_LAB.md on real hardware if available. Physical M0A acceptance is incomplete. See worklog/M0A.md for the partial AYN Thor run. Keep working independently on native panel coverage, lifecycle and safe storage. New Bark matrix, land boundaries and the isolated Map study are in 50dc6c2. e278d77 adds the local terrain cache, 18 textured surfaces and 654 triangles. f2a6a0c validates all 17 placements and renders four exteriors with doors from six local models. Next verify one doorway event and destination using the local data and bounded synthetic tests. Keep New Bark isolated until terrain, height and event integration pass. No bulk import. See doc 15 and worklog/M0B.md.
4. Preserve the professor-led opening and uniform, and use HeartGold as primary local graphics input. Do not publish caches, ROMs, saves, previews or debug builds. Before every commit run `python tools/audit_index.py`, review staged files, then use `--push` and inspect outgoing commits before a normal push.

## V8 design update
Read docs/22_AETHERIS_CITY_AND_TRAINER_RPG.md and the v8 acceptance fields in data/backlog.json. 8d239d0 adds optional identity and a Sora journal. 4649a2c connects the city courtyards, garden and public hall. 3950889 adds a permanent partner, Dyanari’s practical, rematches and free Centre recovery. Preserve field-1 through field-7. The 16 December build starts new trainers in private dorm rooms. The 28 streets, 142 campus interiors, two trails, PC catches, two gyms, free return, two lessons, prints, tram and rental courts are playable. Review worklog/M1.md and docs/21_FIELD_LAB.md before changing the opening or saves. Next add usable lesson tools, deeper facility interactions, distinct shops and schedules, and the next regional routes. Verify dorm start, dual-display controls, capture and class return on a real device. Keep the academy partner and initial practical result through each transition. Continue independent work while hardware tests are blocked. Main is authoritative.

## Charizard transport amendment
Read doc 23 and `data/charizard_transport.json` before onboarding/travel work. M1 now includes professor-led lab departure for two regions, free Pokégear return and resume after the first required lesson. Preserve existing gym routes and starter claims. Run `python -m unittest discover -s tests` including `test_charizard_transport_design.py`. No reset of existing importer, Field Lab or device tasks.

## Themed gym amendment
Read doc 24 and `data/themed_gyms.json` before gym/battle authoring. Preserve existing two-region slice and device/import tasks; implement shared challenge contracts in the appropriate milestones, then all 32 original-region venues in M7. Run `python -m unittest discover -s tests` including `test_themed_gyms_design.py`. No restart or scope change to the other 48 gyms.

## Campaign/faction and market amendment
Read docs 25–26 and the three new data manifests before quest, shop and world simulation implementation. Add a small opposed-faction choice and dynamic two-way shop slice without resetting existing capture/storage/lab-departure work. Run the existing suite including `tests/test_campaign_economy_design.py`. Preserve all prior milestones, gym/lesson and transport rules; all new content remains planned until native acceptance.

## Trainer Constellation amendment
Read doc 27 and the talent manifest/graph generator. Follow additive talent acceptance fields; implement a small point/XP/effect slice without displacing existing capture/storage and transport work. Run existing host tests including `test_trainer_talent_design.py`. Do not count graph generation as playable progression. Keep old saves, evidence and all physical-device gates.

## Trainer progression amendment
Read doc 28 and the trainer progression manifest before implementing trainer XP or career mastery. Add small level-up/milestone preview to the existing talent slice; do not displace capture, storage, lab departure or importer work. Run existing host tests including `test_trainer_progression_design.py`. Full reward content, mastery and legacy remain planned until runtime acceptance.

## Persistent AI trainers amendment
Read doc 29 and persistent trainer manifest; follow additive backlog. Begin with two persistent trainer fixtures after existing capture/storage/transport dependencies, then shared scheduler, actual-roster battles/trades and population. Run existing tests including `test_persistent_trainers_design.py`. No reset of existing progress or evidence; host design checks are not native acceptance.
