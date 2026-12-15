# Resume Zipangu

1. Read AGENTS.md, STATUS.md, data/backlog.json, the active v7 docs and the latest changes. Main contains the native spike and local graphics import. See worklog/M0A.md and M0B.md.
2. Run `powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build.ps1 -TestsOnly`. Last runs passed 51 host tests, 99 native checks and the Windows field smoke. The active tools are repo-local on C. No D drive needed.
3. Follow docs/21_FIELD_LAB.md on real hardware if available. Physical M0A gates are BLOCKED. Keep working independently on native panel coverage, lifecycle and safe storage. Next importer task is a bounded DS matrix and land-data reader with synthetic fixtures for one verified town. No real town acceptance until all requirements in doc 15 pass.
4. Preserve the professor-led opening and uniform, and use HeartGold as primary local graphics input. Do not publish caches, ROMs, saves, previews or debug builds. Before every commit run `python tools/audit_index.py`, review staged files, then use `--push` and inspect outgoing commits before a normal push.

## V8 design update
Read `docs/22_AETHERIS_CITY_AND_TRAINER_RPG.md` and the new v8 acceptance fields in `data/backlog.json`. Keep the existing next importer/device tasks above; then fold house/background/profession selection, city graph, centre/park/academy/airport and representative facilities into the M1 slice. Do not build the full city first or reset existing Field Lab work. New scope is planned only. Record independent physical-device blockers and proceed on unrelated tasks. Repo main is authoritative; do not overwrite it with a ZIP.

## Charizard transport amendment
Read doc 23 and `data/charizard_transport.json` before onboarding/travel work. M1 now includes professor-led lab departure for two regions, free Pokégear return and resume after the first required lesson. Preserve existing gym routes and starter claims. Run `python -m unittest discover -s tests` including `test_charizard_transport_design.py`. No reset of existing importer, Field Lab or device tasks.

## Themed gym amendment
Read doc 24 and `data/themed_gyms.json` before gym/battle authoring. Preserve existing two-region slice and device/import tasks; implement shared challenge contracts in the appropriate milestones, then all 32 original-region venues in M7. Run `python -m unittest discover -s tests` including `test_themed_gyms_design.py`. No restart or scope change to the other 48 gyms.
