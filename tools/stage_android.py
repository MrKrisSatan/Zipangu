"""Reproduce a Godot 4.8 Gradle template overlay in the ignored build directory."""
import shutil
import sys
import zipfile
from pathlib import Path

root = Path(__file__).resolve().parents[1]
dest = root / "client/android/build"
template = Path(sys.argv[1])
if not (dest / "build.gradle").exists():
    if dest.exists() and any(dest.iterdir()):
        raise SystemExit("Unexpected Android build directory")
    with zipfile.ZipFile(template / "android_source.zip") as archive:
        archive.extractall(dest)
    (dest.parent / ".build_version").write_text("4.8.stable", encoding="utf-8")
if (dest.parent / ".build_version").read_text().strip() != "4.8.stable":
    raise SystemExit("Use a matching 4.8.stable Gradle template")
(dest / ".gdignore").touch()
main = dest / "dataLib/src/main"
code = main / "java/org/zipangu/fieldlab"
code.mkdir(parents=True, exist_ok=True)
shutil.copyfile(root / "native/android/ZipanguDisplay.kt", code / "ZipanguDisplay.kt")
manifest = main / "AndroidManifest.xml"
text = manifest.read_text(encoding="utf-8")
tag = '<meta-data android:name="org.godotengine.plugin.v2.ZipanguDisplay" android:value="org.zipangu.fieldlab.ZipanguDisplay" />'
if tag not in text:
    if text.count("</application>") != 1:
        raise SystemExit("Unexpected Android manifest")
    manifest.write_text(text.replace("</application>", tag + "\n    </application>"), encoding="utf-8")
