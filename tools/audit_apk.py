"""Synthetic field build only. Reject unexpected project assets and private extensions."""
import re
import sys
from pathlib import Path
from zipfile import ZipFile

asset = re.compile(r"assets/(?:_cl_|assets\.sparsepck|project\.binary|crest\.svg(?:\.import)?|"
                   r"main\.tscn\.remap|(?:core/(?:slot|state|identity|city|practical|journey|roster|training|market|expedition|campus|campus_life|interior_plan)|game/(?:island|garden|promenade|interiors|streets)|platform/(?:router|heartgold|town|land_model|buildings)|ui/(?:panel|arrival|practical_view|campus_view)|main)\.gd(?:c|\.remap)|"
                   r"\.godot/(?:uid_cache\.bin|global_script_class_cache\.cfg|"
                   r"imported/crest\.svg-[a-f0-9]+\.ctex|exported/\d+/export-[a-f0-9]+-main\.scn))")
with ZipFile(sys.argv[1]) as apk:
    files = apk.namelist()
    if apk.read("assets/crest.svg") != (Path(__file__).resolve().parents[1] / "client/crest.svg").read_bytes():
        raise SystemExit("Unexpected icon content")
    for name in files:
        if name.startswith("assets/") and not asset.fullmatch(name):
            raise SystemExit("Unexpected asset " + name)
        if name.lower().endswith((".nds",".gba",".nsp",".3ds",".jks",".sav",".zipangusave",".keystore")):
            raise SystemExit("Private file in APK")
    if not any(b"Lorg/zipangu/fieldlab/ZipanguDisplay;" in apk.read(n) for n in files if n.endswith(".dex")):
        raise SystemExit("Missing plugin class")
    if "assets/main.gdc" not in files or apk.testzip():
        raise SystemExit("Invalid game package")
    print("APK field asset and plugin checks passed")
