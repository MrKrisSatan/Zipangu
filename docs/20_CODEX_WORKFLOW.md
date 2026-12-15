# 20 — Codex implementation workflow and handoff
## Task slicing
Start each session with AGENTS.md, STATUS.md, relevant docs and git diff; do not repeatedly re-read archived v6. One milestone subtask at a time. Write failing test or fixture, implement smallest complete slice, run exact tests, update evidence and status, commit locally if authorised. Keep a `worklog/` per milestone and `toolchain.lock.json`; log failures and unknowns. Never use private ROM in cloud tasks; local Codex on Windows/Bazzite for import and device builds. Cloud tasks only synthetic fixtures and non-proprietary logic. No assumption of unlimited Codex usage; batch deterministic generation via scripts, avoid unnecessary repeated model calls. Use difficult reasoning for architecture/import/battle correctness; simpler coding passes for tests/content transformations. No promised delivery estimates.

## First ten tasks
1. M0 inspect versions, licence and current data tests; pin toolchain and create minimal Godot project, no ROM needed.
2. M0A desktop synthetic map/player movement, command bus and Pokégear, dual windows and split layouts.
3. M0A Android arm64 debug export, touch/controller and SAF picker smoke test.
4. M0A Thor native display capability probe, attach lower host, touch and controller focus, fallback, lifecycle tests. User must install/test on actual device if Codex lacks access.
5. M0B read-only ROM fingerprint registry and synthetic bounded parsers; inspect verified HeartGold source locally.
6. M0B import actual town, collision, field sprites/audio and warp; verify no source mutation.
7. M1 portable save and battle/capture/party/PC loop, deterministic test fixtures.
8. M1 academy intro + Dyanari + two region trips and enrolment, first gym, lesson and tool.
9. M1 bonds, Eclipse encounter and wardrobe; test both screens, platform saves.
10. M2 stress and correctness, content coverage tools and go/no-go review before mass authoring.

## Reusable task prompt
Read the relevant active docs and current status. Implement [one milestone subtask]. Preserve all existing behaviour, use synthetic inputs unless local rights-cleared assets required, write tests first where practical, run and record exact commands, identify blockers, update backlog/status only on evidence, provide a clear local handoff. Do not mark a feature complete on a mockup or host-only test.

## Definition of done
Data-ready means valid manifest only. Compiled means successful native build. Client-verified means actual native gameplay/test; device-verified means actual named hardware and build hash; release-verified means all applicable platform gates and coverage reports passed. Report skipped tests and failing gates. No patch, no emulator requirement, no permanent scope reductions without approval.
