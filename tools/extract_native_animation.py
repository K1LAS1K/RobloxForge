"""Inspect or export one native KeyframeSequence from an authorized binary place.
Offline only; no script execution, network, or external asset resolution.
Limited to ordinary Keyframe/Pose trees and CFrame orientation encodings 0/2.
"""
import argparse
from collections import defaultdict
import hashlib
import json
import math
from pathlib import Path
import struct
import xml.etree.ElementTree as ET
import zipfile
from review_binary import decompress, string, MAX_CHUNK, MAX_TOTAL

CLASSES = {"KeyframeSequence", "Keyframe", "Pose"}
ALLOW = {"KeyframeSequence": {"Name","Loop","Priority","AuthoredHipHeight"},
         "Keyframe": {"Name","Time"},
         "Pose": {"Name","CFrame","Weight","EasingStyle","EasingDirection"}}
TYPES = {"Name":1,"Loop":2,"Priority":18,"AuthoredHipHeight":4,"Time":4,
         "CFrame":16,"Weight":4,"EasingStyle":18,"EasingDirection":18}

def u32(b,p=0):
    return struct.unpack_from("<I",b,p)[0]

def words(b,n):
    if len(b)!=4*n:
        raise ValueError("invalid interleaved array")
    return [int.from_bytes(bytes(b[j*n+i] for j in range(4)),"big") for i in range(n)]

def refs(b,n):
    out=[]; previous=0
    for v in words(b,n):
        previous+=(v>>1)^-(v&1)
        out.append(previous)
    return out

def floats(b,n):
    result=[struct.unpack(">f",((v>>1)|((v&1)<<31)).to_bytes(4,"big"))[0] for v in words(b,n)]
    if not all(math.isfinite(v) for v in result):
        raise ValueError("nonfinite float")
    return result

def values(b,n,typ):
    if typ==1:
        result=[]; p=0
        for _ in range(n):
            s,p=string(b,p);result.append(s.decode("utf8"))
        if p!=len(b):raise ValueError("trailing strings")
        return result
    if typ==2:
        if len(b)!=n or any(x not in (0,1) for x in b):raise ValueError("invalid bool")
        return [bool(x) for x in b]
    if typ==4:return floats(b,n)
    if typ==18:return words(b,n)
    if typ==16:
        rotations=[];p=0
        for _ in range(n):
            code=b[p];p+=1
            if code==2:rot=[1,0,0,0,1,0,0,0,1]
            elif code==0:
                rot=list(struct.unpack_from("<9f",b,p));p+=36
            else:raise ValueError(f"unsupported orientation code {code}")
            if not all(math.isfinite(x) and abs(x)<=1.001 for x in rot):raise ValueError("invalid rotation")
            for row in range(3):
                for other in range(3):
                    dot=sum(rot[row*3+j]*rot[other*3+j] for j in range(3))
                    if abs(dot-(1 if row==other else 0))>.02:raise ValueError("nonorthogonal rotation")
            det=rot[0]*(rot[4]*rot[8]-rot[5]*rot[7])-rot[1]*(rot[3]*rot[8]-rot[5]*rot[6])+rot[2]*(rot[3]*rot[7]-rot[4]*rot[6])
            if abs(det-1)>.02:raise ValueError("invalid determinant")
            rotations.append(rot)
        if len(b)-p!=12*n:raise ValueError("invalid translation length")
        axes=[floats(b[p+4*n*j:p+4*n*(j+1)],n) for j in range(3)]
        result=[list(x)+r for x,r in zip(zip(*axes),rotations)]
        if any(abs(x)>100000 for r in result for x in r[:3]):raise ValueError("translation outside limit")
        return result
    raise ValueError("unsupported property type")

def parse(raw):
    if len(raw)>MAX_CHUNK or len(raw)<32 or not raw.startswith(b"<roblox!\x89\xff\r\n\x1a\n"):
        raise ValueError("expected bounded binary Roblox input")
    classes={}; kinds={}; data=defaultdict(dict); names={}; parents={}; sequences=[]
    offset=32;total=0;ended=False
    while offset<len(raw):
        tag,c,n,_=struct.unpack_from("<4sIII",raw,offset);offset+=16
        size=c or n;total+=n
        if n>MAX_CHUNK or total>MAX_TOTAL or size>len(raw)-offset:raise ValueError("chunk bounds")
        payload=raw[offset:offset+size];offset+=size
        if tag==b"END\0":ended=True;break
        if tag not in (b"INST",b"PROP",b"PRNT"):continue
        b=decompress(payload,n) if c else payload
        if tag==b"INST":
            ident=u32(b);name,p=string(b,4);cls=name.decode("utf8");count=u32(b,p+1)
            ids=refs(b[p+5:p+5+4*count],count)
            if ident in classes or len(set(ids))!=count or any(r in kinds for r in ids):raise ValueError("duplicate instance")
            classes[ident]=(cls,ids);kinds.update((r,cls) for r in ids)
            if cls=="KeyframeSequence":sequences.extend(ids)
        elif tag==b"PROP":
            ident=u32(b);name,p=string(b,4);name=name.decode("utf8")
            cls,ids=classes[ident];typ=b[p]
            if name!="Name" and (cls not in CLASSES or name not in ALLOW[cls]):continue
            if typ!=TYPES[name]:raise ValueError("unexpected property encoding")
            for r,v in zip(ids,values(b[p+1:],len(ids),typ)):
                if name=="Name":names[r]=v
                if cls in CLASSES:data[r][name]=v
        else:
            count=u32(b,1)
            if len(b)!=5+8*count or b[0]!=0:raise ValueError("parent layout")
            for child,parent in zip(refs(b[5:5+4*count],count),refs(b[5+4*count:],count)):
                if child in parents:raise ValueError("duplicate parent")
                parents[child]=parent
    if not ended:raise ValueError("missing END")
    children=defaultdict(list)
    for child,parent in parents.items():children[parent].append(child)
    return kinds,data,names,parents,children,sequences

def inspect_sequence(parsed,index):
    kinds,data,names,parents,children,sequences=parsed
    if not 0<=index<len(sequences):raise ValueError("sequence index outside range")
    root=sequences[index];stack=[root];seen=set();frames=[];poses=0
    while stack:
        r=stack.pop()
        if r in seen:raise ValueError("cycle or duplicate")
        seen.add(r)
        if len(seen)>100000:raise ValueError("sequence too large")
        cls=kinds[r]
        expected={"KeyframeSequence":{"Keyframe"},"Keyframe":{"Pose"},"Pose":{"Pose"}}[cls]
        for child in children[r]:
            if kinds.get(child) not in expected:raise ValueError("unsupported animation descendant")
            stack.append(child)
        if cls=="Keyframe":frames.append(data[r]["Time"])
        if cls=="Pose":poses+=1
    path=[];r=root;seen_path=set()
    while r in names:
        if r in seen_path:raise ValueError("parent cycle")
        seen_path.add(r);path.append(names[r]);r=parents.get(r,-1)
    return {"index":index,"path":"/".join(reversed(path)),"keyframes":len(frames),"poses":poses,"duration":max(frames,default=0)}

def export(parsed,index):
    info=inspect_sequence(parsed,index)
    kinds,data,_,_,children,sequences=parsed
    document=ET.Element("roblox",version="4")
    counter=0
    def append(parent,r,depth=0):
        nonlocal counter
        if depth>64:raise ValueError("pose depth limit")
        counter+=1;cls=kinds[r]
        item=ET.SubElement(parent,"Item",{"class":cls,"referent":f"RBX{counter}"})
        props=ET.SubElement(item,"Properties")
        required={"KeyframeSequence":{"Name","Loop","Priority"},"Keyframe":{"Name","Time"},"Pose":{"Name","CFrame","Weight","EasingStyle","EasingDirection"}}[cls]
        if not required.issubset(data[r]):raise ValueError("missing required property")
        for name,val in data[r].items():
            typ=TYPES[name]
            if typ==16:
                cf=ET.SubElement(props,"CoordinateFrame",name=name)
                for key,v in zip(["X","Y","Z"]+[f"R{i}{j}" for i in range(3) for j in range(3)],val):
                    ET.SubElement(cf,key).text=format(v,".9g")
            else:
                tag={1:"string",2:"bool",4:"float",18:"token"}[typ]
                ET.SubElement(props,tag,name=name).text=str(val).lower() if typ==2 else str(val)
        ordered=children[r]
        if cls=="KeyframeSequence":ordered=sorted(ordered,key=lambda child:data[child]["Time"])
        for child in ordered:append(item,child,depth+1)
    append(document,sequences[index])
    output=ET.tostring(document,encoding="utf-8")+b"\n"
    ET.fromstring(output)
    return output,info

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("source",type=Path)
    p.add_argument("--member",help="exact ZIP member")
    p.add_argument("--index",type=int)
    p.add_argument("--output",type=Path)
    p.add_argument("--expected-sha256")
    p.add_argument("--rights-confirmed",action="store_true")
    a=p.parse_args()
    try:
        if a.member:
            with zipfile.ZipFile(a.source) as z:
                i=z.getinfo(a.member)
                if i.file_size>MAX_CHUNK:raise ValueError("member too large")
                raw=z.read(i)
        else:
            with a.source.open("rb") as f:raw=f.read(MAX_CHUNK+1)
        digest=hashlib.sha256(raw).hexdigest()
        if a.expected_sha256 and digest!=a.expected_sha256:raise ValueError("source hash mismatch")
        if a.output and (a.index is None or not a.rights_confirmed or not a.expected_sha256):
            raise ValueError("export requires exact hash, sequence index and explicit rights confirmation")
        parsed=parse(raw)
        if a.output:
            payload,info=export(parsed,a.index)
            with a.output.open("xb") as f:f.write(payload)
            print(json.dumps({"sourceSHA256":digest,"outputSHA256":hashlib.sha256(payload).hexdigest(),"sequence":info}))
        else:
            print(json.dumps({"sourceSHA256":digest,"sequences":[inspect_sequence(parsed,i) for i in range(len(parsed[-1]))]},indent=2))
    except (OSError,ValueError,KeyError,IndexError,struct.error,zipfile.BadZipFile) as e:
        p.exit(2,f"Extraction refused: {e}\n")

if __name__=="__main__":main()
