"""Read-only fingerprint probe; never claims that a candidate is importable."""
import hashlib, json, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def inspect(path):
    path=Path(path); h1=hashlib.sha1(); h2=hashlib.sha256(); size=0
    with path.open('rb') as f:
        for block in iter(lambda:f.read(1024*1024),b''):
            h1.update(block);h2.update(block);size+=len(block)
    registry=json.loads((ROOT/'data/rom_sources.json').read_text())
    match=next((x for x in registry['sources'] if x['sha1']==h1.hexdigest() or x['sha256']==h2.hexdigest()),None)
    return {'bytes':size,'sha1':h1.hexdigest(),'sha256':h2.hexdigest(),'candidate':match['id'] if match else None,'status':match['status'] if match else 'unknown_revision','import_verified':False}
def main():
    if len(sys.argv)!=2:
        print('Usage: python tools/preflight.py private/roms/heartgold.nds');return 2
    try: result=inspect(sys.argv[1])
    except OSError: print('BLOCKED: select a readable local ROM file.');return 2
    print(json.dumps(result,indent=2));return 0 if result['candidate'] else 1
if __name__=='__main__':sys.exit(main())
