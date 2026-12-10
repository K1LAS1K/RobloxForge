"""Offline binary restoration verification; never execute or load Roblox code."""
import argparse
import hashlib
import json
from pathlib import Path
import struct
import zipfile
from review_binary import decompress, string, MAX_CHUNK, MAX_TOTAL

ROOT=Path(__file__).resolve().parents[1]
MAGIC=b"<roblox!\x89\xff\r\n\x1a\n"
SCRIPT_CLASSES={"Script","LocalScript","ModuleScript","CoreScript"}

def git_blob(raw):
    return hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()

def parse(raw):
    if len(raw)>MAX_CHUNK or len(raw)<32 or not raw.startswith(MAGIC):
        raise ValueError("invalid or oversized Roblox binary")
    header=raw[:32];offset=32;total=0;chunks=[];classes={};props={};ended=False
    while offset<len(raw):
        start=offset
        if len(raw)-offset<16:raise ValueError("truncated chunk header")
        tag,c,n,_=struct.unpack_from("<4sIII",raw,offset);offset+=16
        size=c or n;total+=n
        if n>MAX_CHUNK or total>MAX_TOTAL or size>len(raw)-offset:raise ValueError("chunk bounds")
        payload=raw[offset:offset+size];offset+=size
        key=tag.decode("ascii","replace")
        if tag in (b"INST",b"PROP"):
            b=decompress(payload,n) if c else payload
            ident=struct.unpack_from("<I",b)[0];name,q=string(b,4);name=name.decode("utf8")
            if tag==b"INST":
                if ident in classes:raise ValueError("duplicate class")
                count=struct.unpack_from("<I",b,q+1)[0];classes[ident]=(name,count)
                key=f"INST:{ident}:{name}"
            else:
                cls,count=classes[ident]
                key=f"{cls}.{name}"
                if key in props:raise ValueError("duplicate property")
                props[key]=(b[q],count,b[q+1:])
        chunks.append((key,hashlib.sha256(raw[start:offset]).hexdigest()))
        if tag==b"END\0":
            ended=True;break
    if not ended or offset!=len(raw):raise ValueError("missing END or trailing data")
    return header,chunks,classes,props

def strings(prop):
    typ,n,raw=prop
    if typ!=1 or n>len(raw)//4:raise ValueError("unexpected string property")
    result=[];offset=0
    for _ in range(n):
        v,offset=string(raw,offset);result.append(v)
    if offset!=len(raw):raise ValueError("trailing string data")
    return result

def bools(prop):
    typ,n,raw=prop
    if typ!=2 or len(raw)!=n or any(x not in (0,1) for x in raw):raise ValueError("invalid bool property")
    return list(raw)

def compare(source,output,allowed):
    a,b=parse(source),parse(output)
    if a[0]!=b[0] or a[2]!=b[2] or len(a[1])!=len(b[1]):raise ValueError("header/class/chunk structure changed")
    changed=[]
    for (k,h),(k2,h2) in zip(a[1],b[1]):
        if k!=k2:raise ValueError("chunk order changed")
        if h!=h2:
            if k not in allowed or k not in a[3] or k not in b[3]:raise ValueError("unexpected change: "+k)
            if a[3][k][:2]!=b[3][k][:2]:raise ValueError("property type or count changed: "+k)
            changed.append(k)
    if set(changed)!=set(allowed):raise ValueError("changed properties differ from manifest")
    return changed

def verify_packt(root=ROOT):
    folder=root/"games/restored/packt-obby-original-layout"
    m=json.loads((folder/"manifest.json").read_text(encoding="utf8"))
    raw=(folder/"Game.rbxl").read_bytes()
    if git_blob(raw)!=m["outputGitBlob"]:raise ValueError("output Git blob mismatch")
    _,_,classes,props=parse(raw)
    if sum(n for c,n in classes.values() if c in SCRIPT_CLASSES)!=9:raise ValueError("script count")
    if strings(props["Script.Name"])!=[b"ServerHandler"]:raise ValueError("server identity")
    if strings(props["LocalScript.Name"])!=[b"LocalHandler",b"ToolHandler"]:raise ValueError("client identity")
    if strings(props["Script.Source"])!=[(folder/"ServerHandler.server.luau").read_bytes()]:raise ValueError("server source mismatch")
    if strings(props["LocalScript.Source"])!=[(folder/"LocalHandler.client.luau").read_bytes(),b""]:raise ValueError("client source mismatch")
    if strings(props["ModuleScript.Source"])!=[b"return {}"]*6:raise ValueError("unexpected module code")
    for c in ("Script","LocalScript","ModuleScript"):
        if any(strings(props[c+".LinkedSource"])):raise ValueError("linked code")
    if bools(props["Script.Disabled"])!=[0] or bools(props["LocalScript.Disabled"])!=[0,1]:raise ValueError("active script layout")
    if bools(props["HttpService.HttpEnabled"])!=[0]:raise ValueError("HTTP enabled")
    if strings(props["Sound.SoundId"])!=[b""]*7 or strings(props["ParticleEmitter.Texture"])!=[b""]:raise ValueError("external media")
    if not any(c=="Part" and n==15 for c,n in classes.values()):raise ValueError("original geometry count")
    return m,raw

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--archive",type=Path,help="optional exact uploaded Packt ZIP for original/output comparison")
    a=p.parse_args()
    m,raw=verify_packt()
    report={"outputGitBlob":git_blob(raw),"verified":"script bodies, active flags, empty links and media, HTTP, original part count"}
    if a.archive:
        with zipfile.ZipFile(a.archive) as z:
            i=z.getinfo("Coding-Roblox-Games-Made-Easy-main/Chapter05/ObbyDemo.rbxl")
            if i.file_size>MAX_CHUNK:raise ValueError("oversized member")
            source=z.read(i)
        if hashlib.sha256(source).hexdigest()!=m["sourceSHA256"] or git_blob(source)!=m["sourceGitBlob"]:
            raise ValueError("source identity mismatch")
        report["changedChunks"]=compare(source,raw,m["changedChunks"])
    print(json.dumps(report,indent=2))
if __name__=="__main__":main()
