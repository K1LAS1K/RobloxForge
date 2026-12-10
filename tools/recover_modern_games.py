"""Recover bounded, script-free primitive geometry from seven pinned MIT places.

Never deserialize executable code into a game or copy opaque properties. Source
scripts are read only for inventory; independently authored gameplay is optional.
"""
import argparse
import collections
import hashlib
import json
import math
from pathlib import Path
import re
import struct
import xml.etree.ElementTree as E
import zipfile
from review_binary import decompress, u32, string, SIGNALS
from index_pinned_games import SOURCES, verify

ROOT=Path(__file__).resolve().parents[1]
GAMES={
    'BanglaBattlegrounds_20240706_01':'bangla-battlegrounds',
    'BrokenPVPgame_20240713_01':'broken-pvp',
    'DemonHunting_20240717_04':'demon-hunting',
    'Photon_2':'photon',
    'SaveHer':'save-her',
    'ObbyDemo':'obby-demo',
    'BattleRoyaleDemo':'battle-royale-demo',
}
PRIMITIVES={'Part','WedgePart','CornerWedgePart','TrussPart','SpawnLocation'}
CONTAINERS={'Workspace','Model','Folder','ReplicatedStorage','ServerStorage'}
SCRIPTS={'Script','LocalScript','ModuleScript'}
EXCLUDED_GROUPS={'Dummies','Dummy','Lockheed C-130 Hercules','introcameras','Characters','Tridgery_MedievalAssetPack','AllWeapons','WeaponMeshes'}
NORMALS=((1,0,0),(0,1,0),(0,0,1),(-1,0,0),(0,-1,0),(0,0,-1))
AXES=('X','Y','Z')
ROT=tuple('R%d%d'%(i,j) for i in range(3) for j in range(3))
def sha(b): return hashlib.sha256(b).hexdigest()
def words(b,n):
    if len(b)!=4*n: raise ValueError('word array length')
    return [int.from_bytes(b[k::n],'big') for k in range(n)] if n else []
def floats(b,n):
    return [struct.unpack('>f',((v>>1)|((v&1)<<31)).to_bytes(4,'big'))[0] for v in words(b,n)]
def refs(b,n):
    out=[];p=0
    for v in words(b,n):
        p+=(v>>1)^-(v&1);out.append(p)
    return out
def strs(b,n):
    p=0;out=[]
    for _ in range(n):
        v,p=string(b,p);out.append(v)
    if p!=len(b): raise ValueError('string array length')
    return out
def vectors(b,n):
    if len(b)!=12*n: raise ValueError('vector length')
    return list(zip(*(floats(b[a*4*n:(a+1)*4*n],n) for a in range(3))))
def cframes(b,n):
    rot=[];p=0
    for _ in range(n):
        code=b[p];p+=1
        if code==0:
            rot.append(struct.unpack_from('<9f',b,p));p+=36
        else:
            a,c=divmod(code-1,6)
            x,y=NORMALS[a],NORMALS[c]
            z=(x[1]*y[2]-x[2]*y[1],x[2]*y[0]-x[0]*y[2],x[0]*y[1]-x[1]*y[0])
            rot.append(tuple(v for k in range(3) for v in (x[k],y[k],z[k])))
    return vectors(b[p:],n),rot
def parse(raw):
    if not raw.startswith(b'<roblox!\x89\xff\r\n\x1a\n') or len(raw)<32:raise ValueError('header')
    pos=32;total=0;classes={};props={};ids={};parents={};ended=False
    while pos<len(raw):
        tag,c,n,r=struct.unpack_from('<4sIII',raw,pos);pos+=16
        size=c or n;total+=n
        if n>128*1024*1024 or total>512*1024*1024 or pos+size>len(raw):raise ValueError('chunk bounds')
        payload=raw[pos:pos+size];pos+=size
        if tag==b'END\0':ended=True;break
        if tag not in (b'INST',b'PROP',b'PRNT'):continue
        b=decompress(payload,n) if c else payload
        if len(b)!=n:raise ValueError('chunk size')
        if tag==b'PRNT':
            count,p=u32(b,1)
            children=refs(b[p:p+count*4],count);pr=refs(b[p+count*4:p+count*8],count)
            if len(set(children))!=count or len(b)!=p+count*8:raise ValueError('parent array')
            parents=dict(zip(children,pr));continue
        i,p=u32(b,0);name,p=string(b,p)
        if tag==b'INST':
            count,p=u32(b,p+1)
            if i in classes or count>200000:raise ValueError('class count')
            classes[i]=(name.decode('ascii'),count);ids[i]=refs(b[p:p+4*count],count)
        else:
            if (i,name) in props:raise ValueError('duplicate property')
            props[i,name]=(b[p],b[p+1:])
    if not ended or pos!=len(raw):raise ValueError('termination')
    names={};kinds={}
    for i,(cls,n) in classes.items():
        t,b=props[i,b'Name']
        if t!=1:raise ValueError('name encoding')
        for ref,name in zip(ids[i],strs(b,n)):
            if ref in kinds:raise ValueError('duplicate referent')
            kinds[ref]=cls;names[ref]=name.decode('utf8','replace')
    return classes,props,ids,parents,names,kinds
def label(s):
    # Do not copy arbitrary source strings or control characters.
    return re.sub(r'[^A-Za-z0-9 _.-]','_',s)[:64] or 'Part'
def valid_geom(size,pos,rot):
    if not all(math.isfinite(v) for v in (*size,*pos,*rot)):return False
    if not all(0<v<=2048 for v in size) or any(abs(v)>1000000 for v in pos):return False
    if any(abs(sum(rot[a*3+k]*rot[b*3+k] for k in range(3))-(a==b))>.03 for a in range(3) for b in range(3)):return False
    det=rot[0]*(rot[4]*rot[8]-rot[5]*rot[7])-rot[1]*(rot[3]*rot[8]-rot[5]*rot[6])+rot[2]*(rot[3]*rot[7]-rot[4]*rot[6])
    return abs(det-1)<.03
def recover(raw,ident):
    classes,props,ids,parents,names,kinds=parse(raw)
    def ancestors(ref):
        a=[];seen={ref}
        while ref in parents and parents[ref]!=-1:
            ref=parents[ref]
            if ref in seen or ref not in kinds:raise ValueError('bad hierarchy')
            seen.add(ref);a.append(ref)
        return a
    rig_models={parents[r] for r,c in kinds.items() if c=='Humanoid' and r in parents}
    metadata=collections.defaultdict(dict);script_records=[];clips=[]
    for i,(cls,n) in classes.items():
        if cls in SCRIPTS:
            t,b=props[i,b'Source']
            if t!=1:raise ValueError('unsupported script encoding')
            for k,src in enumerate(strs(b,n)):
                flags=[key for key,pat in SIGNALS.items() if re.search(pat,src.decode('utf8','replace'),re.I)]
                script_records.append(dict(className=cls,name=label(names[ids[i][k]]),sourceSHA256=sha(src),sourceBytes=len(src),signals=flags,disposition='not transferred'))
        elif cls=='IntValue' and ident=='obby-demo':
            t,b=props[i,b'Value']
            if t!=27 or len(b)!=8*n:raise ValueError('IntValue encoding')
            for k,r in enumerate(ids[i]):
                name=names[r]
                if name not in {'Damage','Stage','Reward'}:continue
                v=int.from_bytes(b[k::n],'big');v=(v>>1)^-(v&1)
                if not 1<=v<=100:raise ValueError('unexpected obby metadata')
                metadata[parents[r]][name]=v
        elif cls=='KeyframeSequence':
            for r in ids[i]:
                clips.append(dict(name=label(names[r]),sourceReferent=r,keyframes=sum(1 for child,par in parents.items() if par==r and kinds[child]=='Keyframe'),disposition='rights review pending; actual poses not published'))
    groups=collections.defaultdict(list);excluded=collections.Counter()
    for i,(cls,n) in classes.items():
        if cls not in PRIMITIVES:continue
        def get(key,typ):
            t,b=props[i,key]
            if t!=typ:raise ValueError('property encoding '+str(key))
            return b
        pos,rot=cframes(get(b'CFrame',16),n)
        size=vectors(get(b'size',14),n)
        color=get(b'Color3uint8',26)
        anchored=get(b'Anchored',2);collide=get(b'CanCollide',2)
        transparency=floats(get(b'Transparency',4),n)
        shape=words(get(b'shape',18),n) if cls=='Part' else [1]*n
        if len(color)!=3*n or len(anchored)!=n or len(collide)!=n:raise ValueError('property bounds')
        for k,r in enumerate(ids[i]):
            a=ancestors(r)
            if not a or any(kinds[v] not in CONTAINERS or v in rig_models or names[v] in EXCLUDED_GROUPS for v in a):
                excluded['non-map hierarchy']+=1;continue
            root=kinds[a[-1]]
            if root=='Workspace':
                group=names[a[-2]] if len(a)>1 else 'Ground'
                if names[r].startswith('Cam') and not collide[k]:excluded['camera marker']+=1;continue
                target=('world',group)
            elif ident=='broken-pvp' and root=='ReplicatedStorage' and len(a)>=3 and names[a[-2]]=='Maps':
                target=('stored-map',names[a[-3]])
            else:
                excluded['outside selected map']+=1;continue
            if not anchored[k] and cls!='SpawnLocation':
                excluded['unanchored']+=1;continue
            tr=transparency[k]
            if not valid_geom(size[k],pos[k],rot[k]) or not math.isfinite(tr) or not 0<=tr<=1 or shape[k] not in range(5):
                excluded['invalid geometry']+=1;continue
            groups[target].append(dict(cls=cls,name=label(names[r]),size=size[k],pos=pos[k],rot=rot[k],rgb=tuple(color[k+a*n] for a in range(3)),collide=bool(collide[k]),tr=tr,shape=shape[k],meta=metadata.get(r,{})))
    return groups,script_records,clips,dict(excluded),collections.Counter({cls:n for cls,n in classes.values()})

class Builder:
    def __init__(self): self.root=E.Element('roblox',version='4');self.n=0
    def prop(self,p,t,k,v):E.SubElement(p,t,name=k).text=str(v)
    def item(self,parent,cls,name):
        self.n+=1;o=E.SubElement(parent,'Item',{'class':cls,'referent':'RBX'+str(self.n)})
        p=E.SubElement(o,'Properties');self.prop(p,'string','Name',name);return o,p
    def vec(self,p,t,k,names,vals):
        v=E.SubElement(p,t,name=k)
        for key,x in zip(names,vals):E.SubElement(v,key).text=format(x,'.9g')
    def part(self,parent,r,as_model=False):
        cls='Part' if as_model and r['cls']=='SpawnLocation' else r['cls']
        o,p=self.item(parent,cls,r['name'])
        self.prop(p,'bool','Anchored','true');self.prop(p,'bool','CanCollide',str(r['collide']).lower());self.prop(p,'bool','CanTouch','false')
        self.prop(p,'float','Transparency',r['tr']);self.prop(p,'Color3uint8','Color3uint8',0xff000000+(r['rgb'][0]<<16)+(r['rgb'][1]<<8)+r['rgb'][2])
        self.vec(p,'Vector3','size',AXES,r['size']);self.vec(p,'CoordinateFrame','CFrame',AXES+ROT,(*r['pos'],*r['rot']))
        if cls=='Part':self.prop(p,'token','shape',r['shape'])
        if cls=='SpawnLocation':
            self.prop(p,'bool','Neutral','true');self.prop(p,'int','Duration',0)
        for name,value in r['meta'].items():
            _,m=self.item(o,'IntValue',name);self.prop(m,'int64','Value',value)
    def spawn(self,parent,pos):
        self.part(parent,dict(cls='SpawnLocation',name='RecoverySpawn',size=(6,1,6),pos=pos,rot=(1,0,0,0,1,0,0,0,1),rgb=(80,160,120),collide=True,tr=0,shape=1,meta={}))
    def bytes(self):return E.tostring(self.root,encoding='utf-8')

def check(raw,code=None):
    root=E.fromstring(raw);items=list(root.iter('Item'))
    allowed=PRIMITIVES|{'Model','Folder','Workspace','ServerScriptService','IntValue','Script'}
    if len({x.get('referent') for x in items})!=len(items) or any(x.get('class') not in allowed for x in items):raise ValueError('output class/ref')
    scripts=[x for x in items if x.get('class')=='Script']
    if (code is None and scripts) or (code is not None and (len(scripts)!=1 or scripts[0].findtext('./Properties/ProtectedString[@name="Source"]')!=code)):raise ValueError('unexpected script')
    props={'Name','Anchored','CanCollide','CanTouch','Transparency','Color3uint8','size','CFrame','shape','Neutral','Duration','Value','Source','Disabled'}
    for x in items:
        for p in x.findall('./Properties/*'):
            if p.get('name') not in props or p.tag in {'Ref','Content','BinaryString'}:raise ValueError('opaque property')
    return collections.Counter(x.get('class') for x in items)

def save(path,data):
    path.parent.mkdir(parents=True,exist_ok=True);path.write_bytes(data)
def jsonfile(path,data):save(path,(json.dumps(data,indent=2)+'\n').encode())
def build(archives,output):
    games=output/'games/recovered';assets=output/'assets/models/recovered'
    records=[];models=[];animations=[]
    for spec in SOURCES:
        if spec['id'] not in {'roblox-games','packt-examples'}:continue
        archive=archives/spec['archive'];verify(archive,spec)
        with zipfile.ZipFile(archive) as z:
            lic=z.read(next(n for n in z.namelist() if n.endswith('/LICENSE')))
            if b'MIT License' not in lic:raise ValueError('license')
            for dest in (games,assets):save(dest/(spec['id']+'-LICENSE.txt'),lic)
            for f in z.infolist():
                if not f.filename.endswith('.rbxl'):continue
                source=f.filename.split('/',1)[1];ident=GAMES[Path(source).stem]
                raw=z.read(f);sourcehash=sha(raw)
                groups,scripts,clips,excluded,classes=recover(raw,ident)
                for clip in clips:animations.append(dict(source=source,sourceSHA256=sourcehash,**clip))
                world={k[1]:v for k,v in groups.items() if k[0]=='world'}
                if not world:raise ValueError('empty world')
                def export(name,sections,selection):
                    b=Builder();m,_=b.item(b.root,'Model',label(name))
                    for group,rows in sections.items():
                        g,_=b.item(m,'Model',label(group))
                        for r in rows:b.part(g,r,True)
                    data=b.bytes();c=check(data)
                    path=assets/spec['id']/(name+'.rbxmx');save(path,data)
                    models.append(dict(path=path.relative_to(output).as_posix(),sourceArchive=spec['id'],source=source,sourceSHA256=sourcehash,selection=selection,parts=sum(c[k] for k in PRIMITIVES),sha256=sha(data)))
                export(ident+'-workspace',world,'anchored primitive workspace geometry')
                for (kind,name),rows in sorted(groups.items()):
                    if kind=='stored-map':
                        export(ident+'-'+label(name).lower().replace(' ','-'),{name:rows},'ReplicatedStorage.Maps.'+name)
                b=Builder();w,_=b.item(b.root,'Workspace','Workspace')
                for group,rows in world.items():
                    if group=='Ground':
                        g=w
                    else:g,_=b.item(w,'Folder',label(group))
                    for r in rows:b.part(g,r)
                if not any(r['cls']=='SpawnLocation' for rows in world.values() for r in rows):
                    # This position is an authored fallback, not source metadata.
                    b.spawn(w,(0,2,0))
                codefile=ROOT/'games/recovered'/ident/'Gameplay.luau'
                code=codefile.read_text() if codefile.exists() else None
                if code and ident in {'bangla-battlegrounds','broken-pvp','demon-hunting','battle-royale-demo'}:
                    code += '\n'+(ROOT/'library/combat/ArenaRuntime.luau').read_text(encoding='utf-8')
                if code:
                    s,_=b.item(b.root,'ServerScriptService','ServerScriptService')
                    _,p=b.item(s,'Script','Game');b.prop(p,'bool','Disabled','false');b.prop(p,'ProtectedString','Source',code)
                data=b.bytes();c=check(data,code)
                path=games/ident/'Game.rbxlx';save(path,data)
                jsonfile(path.parent/'script-review.json',scripts)
                records.append(dict(id=ident,sourceArchive=spec['id'],sourcePath=source,sourceSHA256=sourcehash,path=path.relative_to(output).as_posix(),sha256=sha(data),scriptInstances=len(scripts),sourceClassCounts=dict(classes),classes=dict(c),excludedPrimitiveCounts=excluded,kind='gameplay-adaptation' if code else 'primitive-map-recovery',verification='fresh allowlisted XML; no original executable source; Studio pending'))
    if len(records)!=7 or sum(x['scriptInstances'] for x in records)!=357:raise ValueError('source inventory changed')
    jsonfile(games/'catalog.json',dict(games=records,notice='Recovered primitive layouts; not full original games. All seven contain new local gameplay adaptations. No Studio tests.'))
    jsonfile(assets/'manifest.json',dict(models=models,notice='Only primitive geometry, not MeshParts, terrain, third-party external assets or full original visuals. Source licenses included.'))
    jsonfile(games/'animation-intake.json',dict(clips=animations,notice='Original keyframe clip inventory only; per-clip authorship and redistribution rights not established.'))
    print(f'{len(records)} place files, {len(models)} standalone models, {sum(x["parts"] for x in models)} model parts, {len(animations)} animation candidates, {sum(x["scriptInstances"] for x in records)} source script slots omitted')
if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('archives',type=Path);p.add_argument('output',type=Path);a=p.parse_args();build(a.archives,a.output)
