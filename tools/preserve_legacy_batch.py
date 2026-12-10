"""Preserve 24 remaining MIT historical binary maps, removing unreviewed executable content.
Only the exact user-supplied archive is accepted. Does not execute source.
"""
import argparse
import collections
import hashlib
import json
from pathlib import Path
import re
import struct
import zipfile
from bulk_geometry import verified_members
from review_binary import decompress, u32, string, SIGNALS

ROOT=Path(__file__).resolve().parents[1]
SKIP={'Eagles Castle','Lost Thoughts Fortress','Pirates Heaven'}
SCRIPT={'Script','LocalScript','ModuleScript'}
CLASSES=set('Animation AssetService BadgeService BillboardGui BindableEvent BindableFunction BlockMesh BodyColors BodyForce BodyGyro BodyPosition BodyThrust BodyVelocity BoolValue CFrameValue Camera ChangeHistoryService ClickDetector CollectionService Color3Value Configuration ContextActionService CookiesService CornerWedgePart CylinderMesh Debris Decal FWService Fire Flag FlagStand ForceField Frame GamePassService Geometry GuiMain Hat Hole HopperBin Humanoid ImageButton ImageLabel Instance IntValue Lighting LocalScript ManualWeld Model Motor Motor6D NumberValue ObjectValue Pants Part PhysicsService Players PointLight RenderHooksService ReplicatedStorage RotateP ScreenGui Script ScriptInformationProvider ScriptService Seat Selection SelectionBox SelectionPartLasso ServerScriptService ServerStorage Shirt Sky Smoke Snap SocialService Sound SoundService Sparkles SpawnLocation SpecialMesh SpotLight StarterGui StarterPack StringValue Team Teams TeleportService Terrain TextBox TextButton TextLabel Texture TimerService Tool TweenService UserInputService Vector3Value VehicleSeat VelocityMotor WedgePart Weld Workspace'.split())
CONTENT={b'AnimationId',b'Texture',b'TextureId',b'MeshId',b'Image',b'PantsTemplate',b'ShirtTemplate',b'SoundId',b'SkyboxBk',b'SkyboxDn',b'SkyboxFt',b'SkyboxLf',b'SkyboxRt',b'SkyboxUp'}
PASS_STR={b'Name',b'TimeOfDay',b'Text',b'ToolTip',b'ClusterGridV2'}
REPLACEMENTS={
 'Building with Friends':'cdaf981fba24979c0594115af4f1be4560943e2ea0f3783e69b3087dff40ac56',
 'Community Construction':'5eb3fc89cd4d321c643029920ac0208319a27254ae3bf6ea1d010e5fe9662521',
}
# Exact source hashes and expected script placement/count from renewed review.
INTERACTIONS=json.loads((ROOT/'games/heritage/interaction-slots.json').read_text(encoding='utf-8'))
def sha(raw):return hashlib.sha256(raw).hexdigest()
def parse(raw):
    if not raw.startswith(b'<roblox!\x89\xff\r\n\x1a\n') or len(raw)<32:raise ValueError('invalid header')
    pos=32;chunks=[];classes={};total=0
    while pos<len(raw):
        tag,c,n,r=struct.unpack_from('<4sIII',raw,pos);pos+=16
        size=c or n;total+=n
        if n>128*1024*1024 or total>512*1024*1024 or pos+size>len(raw):raise ValueError('chunk bounds')
        payload=raw[pos:pos+size];pos+=size
        if tag not in (b'INST',b'PROP',b'PRNT',b'END\0'):raise ValueError('unexpected chunk')
        b=decompress(payload,n) if c else payload
        if len(b)!=n:raise ValueError('bad chunk size')
        chunks.append((tag,c,n,r,payload,b))
        if tag==b'INST':
            i,p=u32(b,0);name,p=string(b,p);count,_=u32(b,p+1)
            name=name.decode('ascii')
            if name not in CLASSES or i in classes:raise ValueError('unknown class')
            classes[i]=(name,count)
        if tag==b'END\0':break
    if pos!=len(raw) or chunks[-1][0]!=b'END\0':raise ValueError('bad termination')
    return chunks,classes
def strings(b,p,count):
    out=[]
    for _ in range(count):
        v,p=string(b,p);out.append(v)
    if p!=len(b):raise ValueError('string property trailing bytes')
    return out
def encode(vals):return b''.join(struct.pack('<I',len(v))+v for v in vals)
def getword(b,n,i):return int.from_bytes(bytes(b[j*n+i] for j in range(4)),'big')
def setword(b,n,i,v):
    for j,x in enumerate(v.to_bytes(4,'big')):b[j*n+i]=x
def props_of(chunks,classes):
    props={}
    for idx,(tag,c,n,r,payload,b) in enumerate(chunks):
        if tag!=b'PROP':continue
        i,p=u32(b,0);name,p=string(b,p);typ=b[p];p+=1
        if (i,name) in props or i not in classes:raise ValueError('duplicate or unknown property')
        props[i,name]=(idx,b,p,typ,classes[i][1])
    return props
def refs(b,p,n):
    total=0;out=[]
    for k in range(n):
        a=getword(b[p:p+4*n],n,k);total+=(a>>1)^-(a&1);out.append(total)
    return out
def hierarchy(chunks,classes):
    class_refs={};ref_classes={};parents={}
    for tag,c,n,r,payload,b in chunks:
        if tag==b'INST':
            i,p=u32(b,0);_,p=string(b,p);count,p=u32(b,p+1)
            rr=refs(b,p,count);class_refs[i]=rr
            ref_classes.update({x:classes[i][0] for x in rr})
        if tag==b'PRNT':
            count,p=u32(b,1);children=refs(b,p,count);par=refs(b,p+count*4,count)
            parents=dict(zip(children,par))
    return class_refs,ref_classes,parents
def sanitize(raw,title):
    chunks,classes=parse(raw);props=props_of(chunks,classes)
    class_refs,ref_classes,parents=hierarchy(chunks,classes)
    ref_names={}
    for i,(cls,count) in classes.items():
        _,nb,np,nt,nn=props[i,b'Name']
        if nt!=1:raise ValueError('name encoding')
        ref_names.update(zip(class_refs[i],strings(nb,np,nn)))
    slot_specs=INTERACTIONS.get(title,{})
    matched=collections.Counter()
    edits={};removed=collections.Counter();records=[];mesh_indices={};enabled={}
    replacement=(ROOT/'games/heritage/construction-workshop.luau').read_bytes()
    for i,(cls,count) in classes.items():
        if cls not in SCRIPT:continue
        for field in (b'Name',b'Source',b'LinkedSource',b'Disabled'):
            if (i,field) not in props:raise ValueError('missing script field')
        srcidx,b,p,t,n=props[i,b'Source']
        if t!=1:raise ValueError('unsupported Source encoding')
        values=strings(b,p,n)
        _,nb,np,nt,nn=props[i,b'Name'];names=strings(nb,np,nn)
        _,lb,lp,lt,ln=props[i,b'LinkedSource'];links=strings(lb,lp,ln)
        didx,db,dp,dt,dn=props[i,b'Disabled']
        if dt!=2 or len(db)-dp!=count:raise ValueError('invalid Disabled encoding')
        disabled=bytearray([1]*count)
        for k,v in enumerate(values):
            flags=[key for key,pattern in SIGNALS.items() if re.search(pattern,v.decode('utf8','replace'),re.I)]
            decision='source cleared and disabled'
            out=b''
            if title in REPLACEMENTS and sha(v)==REPLACEMENTS[title]:
                ref=class_refs[i][k]
                if cls!='Script' or names[k]!=b'Leaderboard' or ref_classes.get(parents.get(ref))!='Workspace' or links[k]:raise ValueError('replacement slot mismatch')
                out=replacement;disabled[k]=0;enabled[i,k]=sha(out)
                decision='original source replaced with local workshop'
            elif sha(v) in slot_specs:
                key=sha(v);spec=slot_specs[key];ref=class_refs[i][k];parent=parents.get(ref)
                if cls!='Script' or names[k].decode('utf8')!=spec['name'] or ref_classes.get(parent)!=spec['parentClass'] or (spec.get('parentName') and ref_names.get(parent)!=spec['parentName'].encode()) or links[k]:
                    raise ValueError('interaction slot mismatch')
                out=(ROOT/'games/heritage/interactions'/spec['file']).read_bytes()
                if 'prefix' in spec:out=spec['prefix'].encode()+b'\n'+out
                disabled[k]=0;enabled[i,k]=sha(out);matched[key]+=1
                decision='replaced reviewed local interaction: '+spec['file']
            records.append({'class':cls,'name':names[k].decode('utf8','replace'),'index':k,'sourceSHA256':sha(v),'sourceBytes':len(v),'externalLinkedSource':bool(links[k]),'signals':flags,'decision':decision})
            values[k]=out
        edits[srcidx]=b[:p]+encode(values)
        edits[didx]=db[:dp]+disabled
    if dict(matched)!={key:spec['count'] for key,spec in slot_specs.items()}:raise ValueError('interaction slot counts')
    if len(enabled)!=(1 if title in REPLACEMENTS else 0)+sum(matched.values()):raise ValueError('replacement count')
    for (i,name),(idx,b,p,t,n) in props.items():
        cls=classes[i][0]
        if name in CONTENT or name==b'LinkedSource' or (cls=='StringValue' and name==b'Value'):
            if t!=1:raise ValueError('unsupported content encoding')
            vals=strings(b,p,n);changed=False
            for k,v in enumerate(vals):
                if not v:continue
                if name==b'MeshId':
                    if cls!='SpecialMesh':raise ValueError('unexpected mesh class')
                    midx,mb,mp,mt,mn=props[i,b'MeshType']
                    if mt!=18 or len(mb)-mp!=4*n:raise ValueError('mesh type encoding')
                    if getword(mb[mp:],n,k)==5:mesh_indices.setdefault(i,[]).append(k)
                vals[k]=b'';changed=True;removed[cls+'.'+name.decode()]+=1
            if changed:edits[idx]=b[:p]+encode(vals)
        elif t==1 and name not in PASS_STR and name!=b'Source':
            if any(strings(b,p,n)):raise ValueError('unreviewed string property '+str(name))
    for i,indices in mesh_indices.items():
        for name,value,typ,axes in ((b'MeshType',6,18,1),(b'Scale',0x7f000000,14,3),(b'Offset',0,14,3)):
            idx,b,p,t,n=props[i,name]
            if t!=typ or len(b)-p!=4*n*axes:raise ValueError('mesh encoding')
            data=bytearray(b[p:])
            for k in indices:
                for axis in range(axes):
                    off=axis*4*n;block=data[off:off+4*n]
                    setword(block,n,k,value);data[off:off+4*n]=block
            edits[idx]=b[:p]+data
    result=bytearray(raw[:32])
    for idx,(tag,c,n,r,payload,b) in enumerate(chunks):
        if idx in edits:
            v=edits[idx];result+=struct.pack('<4sIII',tag,0,len(v),r)+v
        else:result+=struct.pack('<4sIII',tag,c,n,r)+payload
    result=bytes(result)
    after,ac=parse(result)
    if ac!=classes or len(after)!=len(chunks):raise ValueError('class change')
    for idx,(before,end) in enumerate(zip(chunks,after)):
        if before[0]!=end[0] or end[-1]!=edits.get(idx,before[-1]):raise ValueError('unexpected mutation')
    ap=props_of(after,ac)
    for (i,name),(idx,b,p,t,n) in ap.items():
        cls=ac[i][0]
        if name in CONTENT or name==b'LinkedSource' or (cls=='StringValue' and name==b'Value'):
            if any(strings(b,p,n)):raise ValueError('opaque string survived')
        if cls in SCRIPT and name==b'Source':
            for k,v in enumerate(strings(b,p,n)):
                if v and sha(v)!=enabled.get((i,k)):raise ValueError('unreviewed source survived')
        if cls in SCRIPT and name==b'Disabled':
            if any(v!=(0 if (i,k) in enabled else 1) for k,v in enumerate(b[p:])):raise ValueError('script enable state')
    return result,dict(sourceSHA256=sha(raw),outputSHA256=sha(result),classes={name:n for name,n in classes.values()},scriptInstances=len(records),originalSourcesCleared=len(records),replacementScripts=len(enabled),removedStringReferences=dict(removed),fileMeshFallbacks=sum(map(len,mesh_indices.values())),scripts=records)
def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('archive',type=Path);p.add_argument('output',type=Path);a=p.parse_args()
    dst=a.output/'games/heritage';dst.mkdir(parents=True,exist_ok=True)
    records=[]
    with zipfile.ZipFile(a.archive) as z:
        members=verified_members(z)
        (dst/'LICENSE').write_bytes(z.read(next(f for name,n,h,f in members if name=='LICENSE')))
        for path,n,h,f in members:
            title=Path(path).stem
            if not path.endswith('.rbxl') or title in SKIP:continue
            raw=z.read(f)
            if not raw.startswith(b'<roblox!'):continue
            out,record=sanitize(raw,title)
            ident=re.sub(r'[^a-z0-9]+','-',title.lower()).strip('-')
            target=dst/ident/'Game.rbxl';target.parent.mkdir(parents=True,exist_ok=True);target.write_bytes(out)
            record.update(id=ident,sourcePath=path,path=target.relative_to(a.output).as_posix(),kind='construction-adaptation' if title in REPLACEMENTS else 'interaction-adaptation' if title in INTERACTIONS else 'inert-historical-environment',verification='binary structural verification; Studio pending')
            scripts=record.pop('scripts')
            (target.parent/'script-review.json').write_text(json.dumps(scripts,indent=2)+'\n')
            records.append(record)
    if len(records)!=24 or sum(r['scriptInstances'] for r in records)!=1452:raise ValueError('unexpected total')
    (dst/'catalog.json').write_text(json.dumps({'games':records,'notice':'24 historical place derivatives; 19 inert-script environments, 2 construction adaptations and 3 interaction adaptations. No original source retained, no runtime verification.'},indent=2)+'\n')
    print(f'{len(records)} places; {sum(x["scriptInstances"] for x in records)} source slots cleared; {sum(x["replacementScripts"] for x in records)} new scripts; {sum(sum(x["removedStringReferences"].values()) for x in records)} string refs removed')
if __name__=='__main__':main()
