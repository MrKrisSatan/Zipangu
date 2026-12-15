# Development log

## 15 December 2026 · M0 environment and source inventory
- Empty remote and unversioned kit. Located the current CODEX_START alongside the kit. Imported active docs, manifests, tests and schemas in 8e0a21e, confirmed main on origin. Historical files and reference image remain local. Git identity is project-local.
- Windows 11 x64, RTX 3060 as reported by CIM. Initial Python 3.12.14 validation and 45 unittests passed. No existing SDK or Godot on PATH. Verified official Godot ZIP, matching TPZ and Temurin against release digests. Initial staging on portable drive due to space. Active portable kit under ignored work on C after free space increased.
- tools/inventory.py with python -m tools.inventory streamed 17 local files to private/inventory.json. One candidate SHA-1 match. DS/GBA header offsets per [DS header](https://fileformats.org/code/firmware/nds/header/) and [GBA header](https://fileformats.org/code/firmware/gba/header/). Language is a hint. 3DS and Switch only filename labels and hashes. No extraction, compatibility promotion or private report in Git.
- Tool pins in toolchain.lock.json. Windows bootstrap in tools/portable.ps1. SDK licence accepted by user. No device in adb devices. Next step is Godot field integration.
