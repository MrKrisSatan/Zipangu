# M0B · Read-only field graphics · 15 December 2026

The user requested immediate HeartGold graphics after the native spike. This is one verified subset. Device acceptance and the town milestone remain open.

## Provenance and constraints

The Windows client and the standalone GDScript converter used the US English IPKE revision 0 dump. Its SHA-1 matches [pret's US build](https://github.com/pret/pokeheartgold/blob/master/heartgold.us/rom.sha1). The exact 128 MiB size, SHA-256 and decoded pack digest are in data/rom_sources.json. A local read of the NitroFS name table identified the indices below. All three selected archive digests were checked against [the US filesystem manifest](https://github.com/pret/pokeheartgold/blob/master/heartgold.us/filesystem.sha1). Indices have meaning only on this fingerprint. No execution, decompression, ARM code or scripts.

| NitroFS | Index | Archive entries | Selected members |
| --- | ---: | ---: | --- |
| a/0/4/4 | 173 | 106 | 3 for 17 ground, edge, water and vegetation textures |
| a/0/7/0 | 199 | 104 | 0 for four architectural and decorative textures |
| a/0/8/1 | 210 | 863 | 213, 214, 35, 68 and 5 for 16 frames each |

See [HGSS resource assignments](https://ds-pokemon-hacking.github.io/docs/generation-iv/resources/hgss-file_structure/), [DS header](https://fileformats.org/code/firmware/nds/header/), [NARC](https://ds-pokemon-hacking.github.io/docs/universal/resources/nitro/file_system/file_narc/), [Nitro 3D format](https://reverseengineering.wiki/index.php/Format%3ABTX0_and_BMD0_%28Nitro_3D%29) and [GBATEK](https://mgba-emu.github.io/gbatek/). FAT location and length come from 0x48 and 0x4C, with eight-byte spans. The decoder validates BTAF/BTNF/GMIF, reads BTX0 block pointer at 0x10 and checks TEX0 dimensions, dictionary strides and payload spans. Only 2-bit and 4-bit indexed square textures up to 64 px, low bits first, RGB555 expanded to RGBA8 and colour-zero transparency per texture. Shared palette offsets are legal. The plan in client/platform/heartgold.gd fixes names, aliases, dimensions and output order. The renderer uses selected frames from the decoded set and composes a new garden, uniform layers, following companion, shop, gauges and rain. Companion is a visual lab example with no starter claim or capture state.

## Evidence
- Independent local inspection with [ndspy 4.2.0](https://github.com/RoadrunnerWMC/ndspy) (GPLv3+, analysis only) and Pillow 13.0.0 (HPND-style licence, analysis only). The reference run needed colour table initialisation, packed palette entries and shared-offset handling. Neither library is bundled or a runtime dependency. Converted pixels matched the independent digest over all 101 images, 441,344 bytes. No source or image bytes in this repository.
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/import_field.ps1` returned ok, repeated import verified the same cache. Full source SHA-256 checked before and after. The field cache is staged in user storage, read back and verified before rename. Snapshots and extracted files stay local. The synthetic suite exercises short and overlong structures, bad indices, synthetic I2/I4 values, transparent and opaque zero, missing palettes and unsupported source. Real tests run only with local material.
- Windows editor and exported executable loaded all 101 entries with `-- --smoke --field-smoke`. Inspected an opt-in local test render and corrected tree overlap at the gauges. Local field export sample over 60 frames gave 16.668 ms median and 16.709 ms p95. No sustained-load or device result.
- Pending actual terrain geometry, model UVs, authentic collision and events, interiors, audio, warps, PC, battle graphics and other adapters. No multi-revision support. Missing or damaged packs select the labelled synthetic renderer without touching saves. Follow doc 15 for full product requirements.
