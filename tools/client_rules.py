"""Executable host reference for native contracts, not Godot or Android runtime."""
from dataclasses import dataclass, field
from pathlib import Path
import hashlib, json, math, os, tempfile

def fit(view_w,view_h,logical_w,logical_h):
    if not all(math.isfinite(v) and v>0 for v in (view_w,view_h,logical_w,logical_h)):
        raise ValueError('invalid dimensions')
    scale=min(view_w/logical_w,view_h/logical_h)
    return ((view_w-logical_w*scale)/2,(view_h-logical_h*scale)/2,scale)

def map_touch(x,y,view_w,view_h,logical_w,logical_h):
    ox,oy,s=fit(view_w,view_h,logical_w,logical_h)
    if not math.isfinite(x) or not math.isfinite(y):return None
    a,b=(x-ox)/s,(y-oy)/s
    return (a,b) if 0<=a<logical_w and 0<=b<logical_h else None

def layout(requested,attachable=False,touchable=False):
    modes={'single','split_stacked','split_side_by_side','desktop_dual_window','android_physical_dual'}
    if requested not in modes:raise ValueError('unknown mode')
    if requested=='android_physical_dual' and not (attachable and touchable):return 'single'
    return requested

@dataclass
class Gate:
    session:str
    context:str='field'
    revision:int=0
    seen:set=field(default_factory=set)
    def accept(self,command,allowed):
        if not isinstance(command,dict):return 'invalid'
        if command.get('session_id')!=self.session:return 'wrong_session'
        key=command.get('id')
        if not isinstance(key,str) or not key:return 'invalid'
        if key in self.seen:return 'duplicate'
        if command.get('context')!=self.context or type(command.get('view_revision')) is not int or command['view_revision']!=self.revision:return 'stale'
        if command.get('action') not in allowed or not isinstance(command.get('payload'),dict) or command.get('source') not in {'touch','controller','keyboard','mouse'}:return 'invalid'
        # Reference: caller commits actual domain mutation atomically with ledger.
        self.seen.add(key);self.revision+=1;return 'accepted'

def canonical(value):return json.dumps(value,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode('utf-8')
def envelope(slot,payload,generation,content_revision='fixture',source_fingerprints=()):
    if type(generation) is not int or generation<0 or not slot or not isinstance(payload,dict):raise ValueError('invalid save fields')
    body={'schema_version':1,'slot_id':slot,'generation':generation,'content_revision':content_revision,'source_fingerprints':list(source_fingerprints),'payload':payload}
    return dict(body,checksum=hashlib.sha256(canonical(body)).hexdigest())
def verify(value):
    if not isinstance(value,dict):raise ValueError('invalid envelope')
    body={k:v for k,v in value.items() if k!='checksum'}
    if body.get('schema_version')!=1:raise ValueError('unsupported schema')
    required={'schema_version','slot_id','generation','content_revision','source_fingerprints','payload'}
    if set(body)!=required or not isinstance(body['slot_id'],str) or not body['slot_id'] or type(body['generation']) is not int or body['generation']<0 or not isinstance(body['payload'],dict) or not isinstance(body['source_fingerprints'],list) or not isinstance(body['content_revision'],str):raise ValueError('invalid save fields')
    if hashlib.sha256(canonical(body)).hexdigest()!=value.get('checksum'):raise ValueError('checksum mismatch')
    return value

def read(path):return verify(json.loads(Path(path).read_text(encoding='utf-8')))
def atomic_write(path,bytes_):
    path=Path(path);path.parent.mkdir(parents=True,exist_ok=True)
    fd,tmp=tempfile.mkstemp(prefix=path.name+'.',suffix='.tmp',dir=path.parent)
    try:
        with os.fdopen(fd,'wb') as f:f.write(bytes_);f.flush();os.fsync(f.fileno())
        os.replace(tmp,path)
        # Directory sync best effort on platforms that permit directory descriptors.
        try:
            d=os.open(path.parent,os.O_RDONLY)
            try:os.fsync(d)
            finally:os.close(d)
        except OSError:pass
    finally:
        if os.path.exists(tmp):os.unlink(tmp)
def save(path,value):
    path=Path(path);verify(value)
    if path.exists():
        old=read(path) # fail closed if corrupt; recover explicitly before writing
        if old['slot_id']!=value['slot_id'] or value['generation']<=old['generation']:raise ValueError('slot/generation conflict')
        atomic_write(path.with_suffix(path.suffix+'.bak'),canonical(old))
    atomic_write(path,canonical(value))
def recover(path):
    path=Path(path); candidates=[]
    for p in (path,path.with_suffix(path.suffix+'.bak')):
        try:candidates.append(read(p))
        except (OSError,ValueError,TypeError):pass
    if not candidates:raise ValueError('no valid save; do not reset')
    if len({x['slot_id'] for x in candidates})!=1:raise ValueError('slot mismatch')
    return max(candidates,key=lambda x:x['generation'])
