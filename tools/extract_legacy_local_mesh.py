"""Recover local built-in mesh shapes from the exact historical MIT archive.
Only anchored visible static groups containing at least one verified local mesh.
No external mesh or texture IDs, scripts, opaque properties or avatar rigs.
"""
import argparse, collections, hashlib, json, math, re, zipfile
from pathlib import Path
import xml.etree.ElementTree as E
from bulk_geometry import verified_members
from recover_modern_games import parse, words, floats, vectors, cframes, valid_geom, label, Builder, save, jsonfile, strs

PRIMITIVES={'Part','WedgePart','CornerWedgePart','TrussPart','SpawnLocation'}
CONTAINERS={'Workspace','Model','Folder'}
MESHES={'SpecialMesh','BlockMesh','CylinderMesh','FileMesh'}
MAX_PARTS=300
def sha(b):return hashlib.sha256(b).hexdigest()
def slug(s):return (re.sub(r'[^a-z0-9]+','-',s.lower()).strip('-') or 'model')[:55]
def extract(raw):
    classes,props,ids,parents,names,kinds=parse(raw)
    children=collections.defaultdict(list)
    for child,parent in parents.items():children[parent].append(child)
    rigs={parents[r] for r,c in kinds.items() if c=='Humanoid' and r in parents}
    groups=collections.defaultdict(list);skipped=collections.Counter()
    mesh_data={}
    for i,(cls,n) in classes.items():
        if cls not in {'SpecialMesh','BlockMesh','CylinderMesh'}:continue
        def get(key,t):
            typ,buf=props[i,key]
            if typ!=t:raise ValueError('mesh encoding: '+str(key))
            return buf
        scale=vectors(get(b'Scale',14),n)
        offset=vectors(get(b'Offset',14),n)
        vertex=vectors(get(b'VertexColor',14),n)
        types=words(get(b'MeshType',18),n) if cls=='SpecialMesh' else [None]*n
        meshids=strs(get(b'MeshId',1),n) if cls=='SpecialMesh' else [b'']*n
        textures=strs(get(b'TextureId',1),n) if cls=='SpecialMesh' else [b'']*n
        for k,ref in enumerate(ids[i]):
            if meshids[k] or textures[k] or (cls=='SpecialMesh' and types[k] not in (0,1,2,3,4,6)):
                continue
            if not all(math.isfinite(v) and .001<=v<=100 for v in scale[k]):continue
            if not all(math.isfinite(v) and abs(v)<=100 for v in offset[k]):continue
            if not all(math.isfinite(v) and 0<=v<=1 for v in vertex[k]):continue
            mesh_data[ref]=(cls,types[k],scale[k],offset[k],vertex[k])

    def chain(ref):
        seen={ref};a=[]
        while ref in parents and parents[ref]!=-1:
            ref=parents[ref]
            if ref in seen or ref not in kinds:raise ValueError('invalid hierarchy')
            seen.add(ref);a.append(ref)
        return a
    for i,(cls,n) in classes.items():
        if cls not in PRIMITIVES:continue
        def get(key,t):
            typ,buf=props[i,key]
            if typ!=t:raise ValueError('encoding: '+str(key))
            return buf
        pos,rot=cframes(get(b'CFrame',16),n)
        sizes=vectors(get(b'size',14),n)
        colors=words(get(b'BrickColor',11),n)
        anchored=get(b'Anchored',2);collide=get(b'CanCollide',2)
        trans=floats(get(b'Transparency',4),n)
        shapes=words(get(b'shape',18),n) if cls=='Part' else [1]*n
        if len(anchored)!=n or len(collide)!=n:raise ValueError('bool array')
        for k,ref in enumerate(ids[i]):
            a=chain(ref)
            if not a or kinds[a[-1]]!='Workspace' or any(kinds[x] not in CONTAINERS or x in rigs for x in a):
                skipped['outside static workspace hierarchy']+=1;continue
            if not anchored[k] or cls=='SpawnLocation':
                skipped['unanchored or spawn']+=1;continue
            mesh_refs=[x for x in children[ref] if kinds.get(x) in MESHES]
            if len(mesh_refs)>1 or (mesh_refs and (cls!='Part' or mesh_refs[0] not in mesh_data)):
                skipped['external or unsupported mesh']+=1;continue
            mesh=mesh_data[mesh_refs[0]] if mesh_refs else None
            if not valid_geom(sizes[k],pos[k],rot[k]) or not math.isfinite(trans[k]) or not 0<=trans[k]<=1 or shapes[k] not in range(5) or not 1<=colors[k]<=1032:
                skipped['invalid or unsupported primitive']+=1;continue
            if trans[k]>=1:
                skipped['invisible marker']+=1;continue
            # Nearest source model retains recognizable object groups. Loose geometry
            # is tiled by position; source world origin is recorded separately.
            model=next((x for x in a if kinds[x]=='Model'),None)
            group=('model',model,names[model]) if model is not None else ('tile',math.floor(pos[k][0]/128),math.floor(pos[k][2]/128))
            groups[group].append(dict(cls=cls,name=label(names[ref]),size=sizes[k],pos=pos[k],rot=rot[k],color=colors[k],collide=bool(collide[k]),tr=trans[k],shape=shapes[k],ref=ref,mesh=mesh))
    return groups,skipped

def build_model(rows,name):
    # Center the actual exported parts for convenient independent insertion.
    origin=tuple(round((min(r['pos'][a] for r in rows)+max(r['pos'][a] for r in rows))/2,6) for a in range(3))
    b=Builder();m,_=b.item(b.root,'Model',label(name))
    geom=[]
    for r in rows:
        cls=r['cls'];o,p=b.item(m,cls,r['name'])
        b.prop(p,'bool','Anchored','true');b.prop(p,'bool','CanCollide',str(r['collide']).lower());b.prop(p,'bool','CanTouch','false')
        b.prop(p,'float','Transparency',r['tr']);b.prop(p,'int','BrickColor',r['color'])
        local=tuple(r['pos'][a]-origin[a] for a in range(3))
        b.vec(p,'Vector3','size',('X','Y','Z'),r['size'])
        b.vec(p,'CoordinateFrame','CFrame',('X','Y','Z')+tuple('R%d%d'%(i,j) for i in range(3) for j in range(3)),(*local,*r['rot']))
        if cls=='Part':b.prop(p,'token','shape',r['shape'])
        if r['mesh']:
            mc,mt,ms,mo,mv=r['mesh']
            _,mp=b.item(o,mc,'Mesh')
            if mc=='SpecialMesh':b.prop(mp,'token','MeshType',mt)
            b.vec(mp,'Vector3','Scale',('X','Y','Z'),ms)
            b.vec(mp,'Vector3','Offset',('X','Y','Z'),mo)
            b.vec(mp,'Vector3','VertexColor',('X','Y','Z'),mv)
        geom.append((cls,tuple(round(x,6) for x in local),tuple(round(x,6) for x in r['size']),tuple(round(x,6) for x in r['rot']),r['color'],r['collide'],round(r['tr'],6),r['shape'],json.dumps(r['mesh'],separators=(',',':'))))
    data=b.bytes()
    root=E.fromstring(data);items=list(root.iter('Item'))
    mesh_count=sum(bool(r['mesh']) for r in rows)
    if len(items)!=len(rows)+mesh_count+1 or items[0].get('class')!='Model':raise ValueError('output count')
    if len({i.get('referent') for i in items})!=len(items):raise ValueError('duplicate referents')
    allowed={'Name','Anchored','CanCollide','CanTouch','Transparency','BrickColor','size','CFrame','shape'}
    for i in items[1:]:
        if i.get('class') in {'SpecialMesh','BlockMesh','CylinderMesh'}:
            p=i.find('Properties')
            if any(x.get('name') not in {'Name','MeshType','Scale','Offset','VertexColor'} or x.tag in {'Ref','Content','ProtectedString','BinaryString'} for x in p):raise ValueError('opaque mesh property')
            if i.get('class')=='SpecialMesh' and int(p.findtext('token[@name="MeshType"]')) not in (0,1,2,3,4,6):raise ValueError('mesh type')
            continue
        if i.get('class') not in PRIMITIVES-{'SpawnLocation'}:raise ValueError('unexpected class')
        p=i.find('Properties')
        if any(x.get('name') not in allowed or x.tag in {'Ref','Content','ProtectedString','BinaryString'} for x in p):raise ValueError('opaque property')
        if p.findtext('bool[@name="Anchored"]')!='true' or p.findtext('bool[@name="CanTouch"]')!='false':raise ValueError('unexpected physics flags')
    key=sha(json.dumps(sorted(geom),separators=(',',':')).encode())
    return data,origin,key

def generate(archive,out):
    dst=out/'assets/models/legacy-local-mesh'
    models=[];duplicates=[];coverage=[];seen={}
    with zipfile.ZipFile(archive) as z:
        members=verified_members(z)
        save(dst/'LICENSE',z.read(next(f for name,n,h,f in members if name=='LICENSE')))
        for path,n,h,f in members:
            if not path.endswith('.rbxl'):continue
            raw=z.read(f)
            if not raw.startswith(b'<roblox!'):continue
            groups,skipped=extract(raw)
            # Preserve small loose groups by combining into a spatial bin.
            final=collections.defaultdict(list)
            for group,rows in groups.items():
                if group[0]=='model' and len(rows)>=3:final[group].extend(rows)
                else:
                    for r in rows:
                        tile=('tile',math.floor(r['pos'][0]/128),math.floor(r['pos'][2]/128))
                        final[tile].append(r)
            count=0;dupes=0;parts=0
            for group,rows in sorted(final.items(),key=lambda x:str(x[0])):
                rows.sort(key=lambda r:r['ref'])
                for start in range(0,len(rows),MAX_PARTS):
                    selected=rows[start:start+MAX_PARTS]
                    if not any(r['mesh'] for r in selected):continue
                    name=group[2] if group[0]=='model' else f'Sector {group[1]} {group[2]}'
                    data,origin,key=build_model(selected,name)
                    origin_info={'sourcePath':path,'sourceSHA256':h,'group':list(group),'sourceOrigin':origin,'sourcePartCount':len(selected),'sourceRefs':[r['ref'] for r in selected]}
                    if key in seen:
                        duplicates.append(dict(**origin_info,sameGeometryAs=seen[key]));dupes+=1;continue
                    ident=f'{slug(Path(path).stem)}-{slug(name)}-{key[:16]}'
                    p=dst/slug(Path(path).stem)/(ident+'.rbxmx')
                    save(p,data);rel=p.relative_to(out).as_posix();seen[key]=rel
                    models.append(dict(id=ident,path=rel,sourcePath=path,sourceSHA256=h,group=list(group),sourceOrigin=origin,sourceRefs=origin_info['sourceRefs'],partCount=len(selected),meshCount=sum(bool(r['mesh']) for r in selected),sha256=sha(data),geometrySHA256=key,license='MIT (Roblox Corporation 2020)',verification='primitive XML reconstruction; Studio import pending'))
                    count+=1;parts+=len(selected)
            coverage.append(dict(sourcePath=path,sourceSHA256=h,models=count,exportedParts=parts,duplicateGroups=dupes,excluded=dict(skipped)))
    if len(coverage)!=27 or len(models)<1 or len(models)>10000:raise ValueError('unexpected extraction coverage')
    jsonfile(dst/'manifest.json',dict(schemaVersion=1,models=models,duplicateCandidates=duplicates,placeCoverage=coverage,notice='Static anchored groups containing local built-in meshes. Positions recentered; source origin and part referents recorded. No external IDs, executable code, dynamic joints, invisible markers or unsupported mesh forms. Includes companion primitive parts that may overlap previous packs. Rounded geometry fingerprint for within-pack duplicates; not full game restoration.'))
    print(f'{len(coverage)} binary places, {len(models)} standalone models, {sum(m["partCount"] for m in models)} exported parts, {sum(m["meshCount"] for m in models)} local meshes, {len(duplicates)} duplicate geometry groups',flush=True)
if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('archive',type=Path);p.add_argument('output',type=Path);a=p.parse_args();generate(a.archive,a.output)
