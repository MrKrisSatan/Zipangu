"""Review the staged tree and every outgoing commit, including deleted paths."""
import re
import subprocess as sp
import sys
from pathlib import PurePosixPath

def git(*args):
    return sp.check_output(["git", *args])

ALLOWED = {".md", ".txt", ".json", ".py", ".gd", ".godot", ".tscn", ".cfg", ".uid",
           ".kt", ".xml", ".gradle", ".ps1", ".sh", ".gdshader", ".svg", ".import"}
FORBIDDEN = {"private", "work", "history", "reference", "build", "local_assets",
             ".godot", ".gradle", "dist", "private_cache", "export_credentials.cfg"}
SECRET = re.compile(r"(?i)(?:-----BEGIN [A-Z ]*PRIVATE KEY|gh[pousr]_[a-z0-9]{30}|github_pat_\w{30}|[A-Z]:[\\/]Users[\\/]|(?:password|secret|token)\s*=\s*['\"][^'\"]{5})")
for name in ("private/roms/input.nds", "private/scan.json", "local_assets/test.png",
             "build/game.apk", "key.jks", "client/.godot/export_credentials.cfg",
             "slot.zipangusave", "slot.zipangusave.0", "cache.rgba", "local-dorm.png", "local-print.png", "local-wild.png", "local-catch.png", "local-field.png", "local-study.png", "local-park.png", "local-airport.png", "local-partners.png", "local-duel.png", "local-starter.png", "town.grid", "new.landpack", "reference/concept.png", "client/android/build/temp.kt"):
    git("check-ignore", "-q", name)
trees = [git("write-tree").decode().strip()]
if "--push" in sys.argv:
    trees += git("rev-list", "HEAD", "--not", "--remotes=origin").decode().splitlines()
seen = set()
batch = sp.Popen(["git","cat-file","--batch"], stdin=sp.PIPE, stdout=sp.PIPE)
for tree in trees:
    for row in git("ls-tree", "-r", "-z", tree).split(b"\0"):
        if not row:
            continue
        meta, raw = row.split(b"\t", 1)
        mode, kind, oid = meta.split()
        name = raw.decode()
        path = PurePosixPath(name.lower())
        if (mode not in (b"100644", b"100755") or FORBIDDEN.intersection(path.parts)
                or (path.suffix not in ALLOWED and name != ".gitignore")):
            sys.exit(f"Review path: {name}")
        if oid in seen:
            continue
        seen.add(oid)
        batch.stdin.write(oid + b"\n")
        batch.stdin.flush()
        _, _, length = batch.stdout.readline().split()
        if int(length) > 512_000:
            sys.exit(f"Review size: {name}")
        data = batch.stdout.read(int(length)).decode("utf-8")
        if batch.stdout.read(1) != b"\n":
            sys.exit("Incomplete blob")
        if "\0" in data or SECRET.search(data) or re.search(r"[a-zA-Z0-9+/]{512}", data):
            sys.exit(f"Review contents: {name}")
batch.stdin.close()
if batch.wait():
    sys.exit("Git read failed")
print(f"Reviewed {len(seen)} distinct UTF-8 blobs, {len(trees)} trees and private exclusions.")
