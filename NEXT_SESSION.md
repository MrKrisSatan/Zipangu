# Resume Zipangu

1. Read AGENTS.md, STATUS.md, data/backlog.json, the active v7 docs and the latest changes. Main contains the native spike and local graphics import. See worklog/M0A.md and M0B.md.
2. Run `powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build.ps1 -TestsOnly`. Last runs passed 51 host tests, 99 native checks and the Windows field smoke. The active tools are repo-local on C. No D drive needed.
3. Follow docs/21_FIELD_LAB.md on real hardware if available. Physical M0A gates are BLOCKED. Keep working independently on native panel coverage, lifecycle and safe storage. Next importer task is a bounded DS matrix and land-data reader with synthetic fixtures for one verified town. No real town acceptance until all requirements in doc 15 pass.
4. Preserve the professor-led opening and uniform, and use HeartGold as primary local graphics input. Do not publish caches, ROMs, saves, previews or debug builds. Before every commit run `python tools/audit_index.py`, review staged files, then use `--push` and inspect outgoing commits before a normal push.
