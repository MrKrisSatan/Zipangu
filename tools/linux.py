"""Local Linux x86-64 Godot kit, no administrator access required."""
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import sys
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
KIT = ROOT / "work/kit-linux"
LOCK = json.loads((ROOT / "toolchain.lock.json").read_bytes())


def download(suffix, digest):
    file = KIT / (digest + ".zip")
    if not file.exists():
        url = "https://github.com/godotengine/godot-builds/releases/download/4.8-stable/Godot_v4.8-stable_" + suffix
        subprocess.run(["curl", "-fLSs", "--retry", "3", url, "-o", str(file) + ".part"], check=True)
        Path(str(file) + ".part").replace(file)
    check = hashlib.sha256()
    with file.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024*1024), b""):
            check.update(chunk)
    if check.hexdigest() != digest:
        raise ValueError(f"Bad download: {file.name}")
    return file


def unpack(file, key, dest):
    dest.parent.mkdir(exist_ok=True, parents=True)
    with ZipFile(file) as archive, archive.open(key) as source, dest.open("wb") as target:
        shutil.copyfileobj(source, target)
    dest.chmod(0o755)


def install():
    KIT.mkdir(exist_ok=True, parents=True)
    binary = KIT / "Godot_v4.8-stable_linux.x86_64"
    if not binary.exists():
        unpack(download("linux.x86_64.zip", LOCK["linux_sha256"]), binary.name, binary)
    (KIT / "_sc_").touch()
    for name in ("linux_debug.x86_64", "linux_release.x86_64", "version.txt"):
        template = KIT / "editor_data/export_templates/4.8.stable" / name
        if not template.exists():
            unpack(download("export_templates.tpz", LOCK["templates_sha256"]), "templates/" + name, template)
    return binary


def main():
    godot = install()
    if "--setup-only" in sys.argv:
        return
    if subprocess.check_output([godot, "--version"], text=True).strip() != LOCK["godot"]:
        raise SystemExit("Godot version mismatch")
    (ROOT / "build").mkdir(exist_ok=True)
    for command in (["tools/validate.py"], ["-m", "unittest", "discover", "-s", "tests"]):
        subprocess.run([sys.executable, *command], cwd=ROOT, check=True)
    for args in (["--editor", "--import", "--quit"], ["--script", "res://tests/run_all.gd"],
                 ["--export-debug", "Linux Desktop", "../build/Zipangu.x86_64"]):
        subprocess.run([godot, "--headless", "--path", "client", *args], cwd=ROOT, check=True)


if __name__ == "__main__":
    main()
