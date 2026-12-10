"""Read Roblox binary INST/PROP string Source properties without running code."""
import collections
import functools
import ctypes as C
import ctypes.util
import hashlib
import re
import struct

MAX_CHUNK = 128 * 1024 * 1024
MAX_TOTAL = 512 * 1024 * 1024
SIGNALS = {'numeric_require': r'\brequire\s*\(\s*\d+', 'dynamic_eval': r'\bloadstring\s*\(', 'http': r'\bHttpService\b|\bHttpGet\b|\bHttpPost\b', 'asset_loader': r'\bInsertService\b|\bLoadAsset\b|\bGetObjects\b', 'network':r'\b(?:OnServerEvent|OnServerInvoke|FireServer|InvokeServer)\b', 'data':r'\bDataStoreService\b', 'legacy_physics':r'\bBody(?:Velocity|Position|Gyro|Force|Thrust)\b'}
SCRIPT_CLASSES={'Script','LocalScript','ModuleScript'}

@functools.lru_cache(maxsize=2)
def decoder(zstd):
    name = 'zstd' if zstd else 'lz4'
    lib = C.CDLL(ctypes.util.find_library(name) or ('libzstd.so.1' if zstd else 'liblz4.so.1'))
    if zstd:
        f = lib.ZSTD_decompress
        f.argtypes = [C.c_void_p,C.c_size_t,C.c_void_p,C.c_size_t]
        f.restype = C.c_size_t
    else:
        f = lib.LZ4_decompress_safe
        f.argtypes = [C.c_void_p,C.c_void_p,C.c_int,C.c_int]
        f.restype = C.c_int
    return lib, f

def decompress(payload, n):
    if n > MAX_CHUNK: raise ValueError('chunk exceeds limit')
    out = C.create_string_buffer(n)
    zstd = payload.startswith(b'\x28\xb5\x2f\xfd')
    lib, f = decoder(zstd)
    size = f(out,n,payload,len(payload)) if zstd else f(payload,out,len(payload),n)
    if size != n: raise ValueError('decompressed size mismatch')
    return out.raw

def u32(b,p): return struct.unpack_from('<I',b,p)[0],p+4

def string(b,p):
    n,p=u32(b,p)
    if n>len(b)-p: raise ValueError('truncated string')
    return b[p:p+n],p+n

def audit(raw):
    if not raw.startswith(b'<roblox!\x89\xff\r\n\x1a\n') or len(raw)<32: raise ValueError('not binary Roblox')
    classes={}; props=[]; offset=32; total=0
    while offset<len(raw):
        tag,c,n,_=struct.unpack_from('<4sIII',raw,offset);offset+=16
        size=c or n; total+=n
        if n>MAX_CHUNK or total>MAX_TOTAL or size>len(raw)-offset: raise ValueError('chunk bounds')
        payload=raw[offset:offset+size];offset+=size
        if tag==b'END\0': break
        if tag not in (b'INST',b'PROP'): continue
        b=decompress(payload,n) if c else payload
        ident,p=u32(b,0); name,p=string(b,p)
        if tag==b'INST':
            count,_=u32(b,p+1); classes[ident]=(name.decode('utf-8','replace'),count)
        elif name in (b'Name',b'Source'):
            props.append((ident,name,b,p))
    names={}; sources={}
    for ident,name,b,p in props:
        if ident not in classes or classes[ident][0] not in SCRIPT_CLASSES or b[p]!=1: continue
        count=classes[ident][1];p+=1
        if count>(len(b)-p)//4: raise ValueError('impossible string count')
        vals=[]
        for _ in range(count):
            s,p=string(b,p);vals.append(s)
        (names if name==b'Name' else sources)[ident]=vals
    counts=collections.Counter(); flagged=[]; scripts=readable=0
    for ident,(cls,count) in classes.items():
        if cls not in SCRIPT_CLASSES: continue
        scripts+=count
        for i,s in enumerate(sources.get(ident,[])):
            if not s.strip(): continue
            readable+=1; t=s.decode('utf-8','replace'); flags=[k for k,v in SIGNALS.items() if re.search(v,t,re.I)];counts.update(flags)
            if flags:
                ns=names.get(ident,[]); flagged.append({'class':cls,'index':i,'name':ns[i].decode('utf-8','replace') if i<len(ns) else '', 'sha256':hashlib.sha256(s).hexdigest(),'signals':flags})
    return {'scriptInstances':scripts,'readableNonempty':readable,'signals':dict(counts),'flagged':flagged}

if __name__ == '__main__':
    import argparse, json
    from pathlib import Path
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('place')
    args=p.parse_args()
    try:
        with Path(args.place).open('rb') as f:
            raw=f.read(MAX_CHUNK+1)
        if len(raw)>MAX_CHUNK: raise ValueError('input exceeds limit')
        print(json.dumps(audit(raw),indent=2))
    except (OSError,ValueError,IndexError,struct.error) as e:
        p.exit(2,f'Review failed: {e}\n')
