"""Read-only inventory. Output stays beside the private library, never in content."""
import json
import os
from pathlib import Path
from tools.preflight import inspect
from tools.headers import inspect_header

ROOT = Path(__file__).resolve().parents[1]

def identify(path):
    result = inspect(path)
    ext = path.suffix.lower()
    result.update(label=path.stem, platform={".nds":"DS", ".gba":"GBA", ".3ds":"3DS",
                  ".nsp":"Switch"}.get(ext, "unknown"), revision=None, language=None,
                  resources="unsupported", evidence="filename only")
    if ext in (".nds", ".gba"):
        with path.open("rb") as f:
            header = f.read(0x200)
        ds = ext == ".nds"
        code, rev = (12, 30) if ds else (172, 188)
        if len(header) < 512:
            result["evidence"] = "short header"
            return result
        product = header[code:code+4]
        if not product.isalnum() or not product.isupper():
            result["evidence"] = "invalid code"
            return result
        result.update(game_code=product.decode(), revision=header[rev],
                      language="likely English (regional code E)" if product.endswith(b"E") else ("likely English (US/EU edition)" if product in (b"IRBO", b"IREO") else None),
                      evidence="header hints only", resources="DS filesystem untested" if ds else "GBA layout untested")
        try:
            result.update(inspect_header(header,result["bytes"],ds))
            result["header_checked"] = True
            if "hg-field-v1" in result["verified_adapters"]:
                result.update(resources="Windows field artwork subset only", language="English", evidence="exact US fingerprint")
        except ValueError as exc:
            result.update(header_checked=False, reason=str(exc))
    return result

def main():
    base = ROOT / "private"
    library = base / "roms"
    if base.resolve() != base or library.resolve() != library or not library.is_dir():
        raise SystemExit("Expected a local private/roms directory")
    entries = []
    for path in sorted(library.iterdir()):
        if not path.is_file() or path.is_symlink() or path.resolve().parent != library:
            continue
        entries.append(identify(path))
    target = base / "inventory.json"
    temp = base / "inventory.json.tmp"
    with temp.open("x", encoding="utf-8") as f:
        json.dump(entries, f, indent=2, ensure_ascii=False)
        f.flush()
        os.fsync(f.fileno())
    temp.replace(target)
    print(len(entries), "local files fingerprinted,", sum(bool(x["candidate"]) for x in entries), "candidate matches, no imports")

if __name__ == "__main__":
    main()
