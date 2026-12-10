"""Offline ParticleEmitter extractor; no scripts executed or remote assets fetched."""
import argparse
import hashlib
import json
import math
from pathlib import Path
import re
import struct
import xml.etree.ElementTree as ET
import zipfile
from collections import defaultdict
from review_binary import decompress, string, MAX_CHUNK, MAX_TOTAL

MAGIC=b"<roblox!\x89\xff\r\n\x1a\n"
SOURCE_FIELDS = {
    "Name":1,"Texture":1,"Acceleration":14,"Brightness":4,"Color":22,"Drag":4,
    "EmissionDirection":18,"Enabled":2,"FlipbookFramerate":23,"FlipbookLayout":18,
    "FlipbookMode":18,"FlipbookStartRandom":2,"Lifetime":23,"LightEmission":4,
    "LightInfluence":4,"LockedToPart":2,"Orientation":18,"Rate":4,"RotSpeed":23,
    "Rotation":23,"Shape":18,"ShapeInOut":18,"ShapePartial":4,"ShapeStyle":18,
    "Size":21,"Speed":23,"SpreadAngle":13,"Squash":21,"TimeScale":4,
    "Transparency":21,"VelocityInheritance":4,"WindAffectsDrag":2,"ZOffset":4,
}
CORE_FIELDS={"Name","Texture","Color","Lifetime","Rate","Size","Transparency","Speed","Enabled"}
ENUMS={k for k,v in SOURCE_FIELDS.items() if v==18}
RANGES={k for k,v in SOURCE_FIELDS.items() if v==23}
SEQUENCES={k for k,v in SOURCE_FIELDS.items() if v==21}
MAX_EMITTERS=20000

def real(v):
    if not math.isfinite(v):raise ValueError("nonfinite property")
    return round(v,6)

def floats(data,n,allow_infinite_rate=False):
    if len(data)!=4*n:raise ValueError("float array length")
    a=[]
    for i in range(n):
        v=int.from_bytes(bytes(data[j*n+i] for j in range(4)),"big")
        x=struct.unpack(">f",((v>>1)|((v&1)<<31)).to_bytes(4,"big"))[0]
        a.append("Infinity" if allow_infinite_rate and x==math.inf else real(x))
    return a

def decode(data,n,typ,allow_infinite_rate=False):
    if not 0<=n<=MAX_EMITTERS:raise ValueError("emitter count")
    if typ==1:
        out=[];p=0
        for _ in range(n):
            v,p=string(data,p)
            if len(v)>4096:raise ValueError("string length")
            out.append(v.decode("utf8","replace"))
        if p!=len(data):raise ValueError("trailing strings")
        return out
    if typ==2:
        if len(data)!=n or any(v not in (0,1) for v in data):raise ValueError("bool array")
        return [bool(v) for v in data]
    if typ==4:return floats(data,n,allow_infinite_rate)
    if typ==18:
        if len(data)!=n*4:raise ValueError("enum array")
        return [int.from_bytes(bytes(data[j*n+i] for j in range(4)),"big") for i in range(n)]
    if typ in (13,14):
        k=typ-11
        if len(data)!=n*4*k:raise ValueError("vector array")
        return [list(v) for v in zip(*(floats(data[i*4*n:(i+1)*4*n],n) for i in range(k)))]
    if typ==23:
        if len(data)!=8*n:raise ValueError("range array")
        return [[real(v) for v in struct.unpack_from("<ff",data,i*8)] for i in range(n)]
    if typ in (21,22):
        k=3 if typ==21 else 5
        out=[];p=0
        for _ in range(n):
            count=struct.unpack_from("<I",data,p)[0];p+=4
            if not 2<=count<=20 or p+count*k*4>len(data):raise ValueError("sequence bounds")
            points=[[real(v) for v in struct.unpack_from("<"+"f"*k,data,p+i*k*4)] for i in range(count)]
            p+=count*k*4
            if points[0][0]!=0 or points[-1][0]!=1 or any(a[0]>b[0] for a,b in zip(points,points[1:])):
                raise ValueError("invalid sequence times")
            out.append(points)
        if p!=len(data):raise ValueError("trailing sequence")
        return out
    raise ValueError("unsupported property type")

def inspect(raw):
    if len(raw)>MAX_CHUNK or len(raw)<32 or not raw.startswith(MAGIC):raise ValueError("invalid binary")
    classes={};props={};offset=32;total=0;ended=False;n=0
    while offset<len(raw):
        if len(raw)-offset<16:raise ValueError("truncated header")
        tag,c,size,_=struct.unpack_from("<4sIII",raw,offset);offset+=16
        length=c or size;total+=size
        if size>MAX_CHUNK or total>MAX_TOTAL or length>len(raw)-offset:raise ValueError("chunk bounds")
        payload=raw[offset:offset+length];offset+=length
        if tag==b"END\0":ended=True;break
        if tag not in (b"INST",b"PROP"):continue
        b=decompress(payload,size) if c else payload
        ident=struct.unpack_from("<I",b)[0];name,p=string(b,4);name=name.decode("utf8")
        if tag==b"INST":
            if ident in classes:raise ValueError("duplicate class")
            count=struct.unpack_from("<I",b,p+1)[0];classes[ident]=(name,count)
            if name=="ParticleEmitter":
                if n or count>MAX_EMITTERS:raise ValueError("emitter class bounds")
                n=count
        elif classes.get(ident,("",0))[0]=="ParticleEmitter" and name in SOURCE_FIELDS:
            if name in props or b[p]!=SOURCE_FIELDS[name]:raise ValueError("property schema mismatch "+name)
            props[name]=decode(b[p+1:],classes[ident][1],b[p],name=="Rate")
    if not ended or offset!=len(raw):raise ValueError("invalid end chunk")
    if n==0:return []
    if not CORE_FIELDS.issubset(props):raise ValueError("missing emitter properties")
    groups=defaultdict(list)
    for i in range(n):
        profile={k:v[i] for k,v in props.items() if k not in ("Name","Texture")}
        groups[json.dumps(profile,sort_keys=True,separators=(",",":"))].append(
            {"index":i,"name":props["Name"][i],"textureReference":props["Texture"][i]})
    return [{"sourceProperties":json.loads(k),"sourceInstances":v} for k,v in groups.items()]

def clamp(v,lo,hi):return min(hi,max(lo,v))
def distinct_times(rows):
    # Preserve raw decoded source points; last value wins for identical rounded time in output.
    return list({row[0]:row for row in rows}.values())

def adapted(source):
    p={k:v for k,v in source.items() if not k.startswith("Flipbook")}
    p["Enabled"]=False
    if p.get("Rate")=="Infinity":p["Rate"]=50
    bounds={"Rate":(0,50),"Brightness":(0,10),"Drag":(0,100),"LightEmission":(0,1),
            "LightInfluence":(0,1),"TimeScale":(0,1),"VelocityInheritance":(0,1),
            "ShapePartial":(0,1),"ZOffset":(-20,20)}
    for k,(lo,hi) in bounds.items():
        if k in p:p[k]=clamp(p[k],lo,hi)
    ranges={"Lifetime":(0,8),"Speed":(0,150),"RotSpeed":(-1000,1000),"Rotation":(-360,360)}
    for k,(lo,hi) in ranges.items():
        if k in p:p[k]=sorted(clamp(v,lo,hi) for v in p[k])
    for k,limit in (("Acceleration",200),("SpreadAngle",180)):
        if k in p:p[k]=[clamp(v,-limit,limit) for v in p[k]]
    p["Color"]=distinct_times([[t,*(clamp(x,0,1) for x in rgb),0] for t,*rgb,e in p["Color"]])
    for k,lo,hi in (("Size",0,20),("Transparency",0,1),("Squash",-1,1)):
        if k in p:
            out=[]
            for t,v,e in p[k]:
                v=clamp(v,lo,hi)
                out.append([t,v,clamp(e,0,min(v-lo,hi-v))])
            p[k]=distinct_times(out)
    return p

def prop(parent,k,v):
    if k in ("Acceleration","SpreadAngle"):
        node=ET.SubElement(parent,"Vector3" if k=="Acceleration" else "Vector2",name=k)
        for axis,x in zip("XYZ",v):ET.SubElement(node,axis).text=str(x)
        return
    if k=="Color" or (k in SEQUENCES and isinstance(v,list)):
        tag="ColorSequence" if k=="Color" else "NumberSequence"
        value=" ".join(str(x) for row in v for x in row)+" "
    elif k in RANGES:tag="NumberRange";value=" ".join(map(str,v))
    elif isinstance(v,bool):tag="bool";value=str(v).lower()
    elif k in ENUMS:tag="token";value=str(v)
    else:tag="float";value=str(v)
    ET.SubElement(parent,tag,name=k).text=value

def xml_asset(asset_id,profile):
    root=ET.Element("roblox",version="4")
    part=ET.SubElement(root,"Item",{"class":"Part","referent":"RBX1"})
    props=ET.SubElement(part,"Properties")
    ET.SubElement(props,"string",name="Name").text=asset_id
    for k,v in (("Anchored",True),("CanCollide",False),("CanTouch",False),("Transparency",1)):
        prop(props,k,v)
    size=ET.SubElement(props,"Vector3",name="size")
    for k in "XYZ":ET.SubElement(size,k).text="1"
    emitter=ET.SubElement(part,"Item",{"class":"ParticleEmitter","referent":"RBX2"})
    props=ET.SubElement(emitter,"Properties")
    ET.SubElement(props,"string",name="Name").text=asset_id
    ET.SubElement(ET.SubElement(props,"Content",name="Texture"),"null")
    for k,v in sorted(profile.items()):prop(props,k,v)
    return ET.tostring(root,encoding="utf8")+b"\n"

def export_archive(archive,out,rights):
    if not rights:raise ValueError("explicit rights confirmation required; no automatic publication")
    if out.exists():raise ValueError("output directory exists")
    # Inspect all candidate files before creating output; never unpack paths.
    files=[];seen_hashes=set()
    with zipfile.ZipFile(archive) as z:
        candidates=[i for i in z.infolist() if not i.is_dir() and i.filename.lower().endswith(".rbxl")]
        if len(candidates)>1000 or sum(i.file_size for i in candidates)>2*1024**3:raise ValueError("archive budget")
        for i in candidates:
            if i.file_size>MAX_CHUNK:raise ValueError("member too large")
            raw=z.read(i)
            if raw.startswith(b"version https://git-lfs.github.com/spec/v1"):continue
            profiles=inspect(raw)
            sha=hashlib.sha256(raw).hexdigest()
            if profiles:
                if sha in seen_hashes:raise ValueError('duplicate source bytes; extract one representative archive member')
                seen_hashes.add(sha);files.append((i.filename,sha,profiles))
    out.mkdir(parents=True,exist_ok=False);assets=[]
    for path,sha,profiles in files:
        for row in profiles:
            first=row["sourceInstances"][0]
            slug=re.sub("[^a-z0-9]+","-",first["name"].lower()).strip("-")[:40] or "particle"
            ident=f"{sha[:16]}-{first['index']}-{slug}"
            filename=ident+".rbxmx";p=adapted(row["sourceProperties"])
            payload=xml_asset(ident,p)
            (out/filename).write_bytes(payload)
            assets.append({"id":ident,"file":filename,"sourcePath":path,"sourceSHA256":sha,
                **row,"adaptedProperties":p,"outputSHA256":hashlib.sha256(payload).hexdigest()})
    report={"sourceArchive":Path(archive).name,"sourceInstances":sum(len(a["sourceInstances"]) for a in assets),
        "uniqueProfiles":len(assets),"assets":assets,"notice":"Native settings only. All disabled, source textures absent. No permission or Studio runtime verdict."}
    (out/"manifest.json").write_text(json.dumps(report,indent=2,ensure_ascii=False)+"\n",encoding="utf8")
    return report

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("archive",type=Path)
    p.add_argument("output",type=Path)
    p.add_argument("--confirm-rights",action="store_true",help="confirm rights for local extraction; not a license audit")
    a=p.parse_args()
    try:r=export_archive(a.archive,a.output,a.confirm_rights)
    except (ValueError,OSError,IndexError,struct.error,zipfile.BadZipFile) as e:p.exit(2,f"Extraction failed: {e}\n")
    print(json.dumps({k:r[k] for k in ("sourceInstances","uniqueProfiles")}))
if __name__=="__main__":main()
