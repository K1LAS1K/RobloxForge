"""Preserve three exact MIT historical binary maps; rewrite only audited properties."""
import argparse
import collections
import hashlib
import json
from pathlib import Path
import struct
import zipfile
from bulk_geometry import verified_members
from review_binary import decompress, u32, string, audit

ROOT=Path(__file__).resolve().parents[1]
SOURCE={
    'Eagles Castle':('eagles-castle','504bf08c305773c579dbb2fa751cf1cbf93a38bfdcfac7afd24e3520d05506ee',0,None,84,90),
    'Lost Thoughts Fortress':('lost-thoughts-fortress','798dc536e28f616ecb2c0ab81b7976ee0f365e7294944af5bd01703e1e2ac751',1,'f439016a94b4df9d9c451d40c2729faf404ba0aa152818bb383e2bec844cbcf6',703,1080),
    'Pirates Heaven':('pirates-heaven','c99b0ffab74aae107501ebb9848d42045eac2cd404f2f1cfc1591b3546fdb6ea',1,'8a6d52b6f32c24845693cf6c3348b24644ea1f02b47bbd4ced676aebe29097a8',85,95),
}
CLASSES=set('AssetService BadgeService BlockMesh Camera ChangeHistoryService CollectionService ContextActionService CookiesService CylinderMesh Debris Decal FWService GamePassService Geometry Instance Lighting Model Part PhysicsService Players RenderHooksService ReplicatedStorage Script ScriptInformationProvider ScriptService Seat Selection ServerScriptService ServerStorage Sky Snap SocialService SoundService SpawnLocation SpecialMesh StarterGui StarterPack TeleportService Terrain TimerService TweenService UserInputService Workspace'.split())
CONTENT={b'MeshId',b'TextureId',b'Texture',b'SkyboxBk',b'SkyboxDn',b'SkyboxFt',b'SkyboxLf',b'SkyboxRt',b'SkyboxUp'}
SCRIPT_CLASSES={'Script','LocalScript','ModuleScript'}
def sha(b):return hashlib.sha256(b).hexdigest()

def parse(raw):
    if not raw.startswith(b'<roblox!\x89\xff\r\n\x1a\n') or len(raw)<32:raise ValueError('invalid binary header')
    chunks=[]; classes={};pos=32;total=0
    while pos<len(raw):
        tag,c,n,res=struct.unpack_from('<4sIII',raw,pos);pos+=16
        size=c or n;total+=n
        if n>128*1024*1024 or total>512*1024*1024 or pos+size>len(raw):raise ValueError('chunk bounds')
        payload=raw[pos:pos+size];pos+=size
        if tag not in (b'INST',b'PROP',b'PRNT',b'END\0'):raise ValueError('unexpected chunk')
        b=decompress(payload,n) if c else payload
        if len(b)!=n:raise ValueError('bad chunk size')
        chunks.append((tag,c,n,res,payload,b))
        if tag==b'INST':
            i,p=u32(b,0);name,p=string(b,p);count,_=u32(b,p+1)
            name=name.decode('ascii')
            if name not in CLASSES or i in classes:raise ValueError('unreviewed class')
            classes[i]=(name,count)
        if tag==b'END\0':break
    if pos!=len(raw) or chunks[-1][0]!=b'END\0':raise ValueError('bad termination')
    return chunks,classes

def string_values(b,p,count):
    vals=[]
    for _ in range(count):
        v,p=string(b,p);vals.append(v)
    if p!=len(b):raise ValueError('string array trailing bytes')
    return vals

def string_bytes(vals):return b''.join(struct.pack('<I',len(v))+v for v in vals)
def interleaved_get(b,count,i):
    return int.from_bytes(bytes(b[j*count+i] for j in range(4)),'big')
def interleaved_set(b,count,i,value):
    for j,v in enumerate(value.to_bytes(4,'big')):b[j*count+i]=v

def sanitize(raw,title):
    ident,original_sha,expected_scripts,script_sha,expected_mesh,expected_remote=SOURCE[title]
    if sha(raw)!=original_sha:raise ValueError('original place mismatch')
    chunks,classes=parse(raw)
    if sum(n for name,n in classes.values() if name in SCRIPT_CLASSES)!=expected_scripts:raise ValueError('script count')
    props={}; mesh_indices={}; removed=collections.Counter(); source_records=[]; replacements={}
    for idx,(tag,c,n,res,payload,b) in enumerate(chunks):
        if tag!=b'PROP':continue
        i,p=u32(b,0);name,p=string(b,p);typ=b[p];p+=1
        cls,count=classes[i]
        if (i,name) in props:raise ValueError('duplicate property')
        props[i,name]=(idx,b,p,typ,count)
        if typ!=1:
            if name in CONTENT or name==b'Source':raise ValueError('unexpected content encoding')
            continue
        vals=string_values(b,p,count)
        if name==b'Source':
            if cls!='Script' or count!=1 or sha(vals[0])!=script_sha:raise ValueError('unexpected original source')
            if ident=='lost-thoughts-fortress':
                replacement=(ROOT/'games/preserved'/ident/'Asteroids.luau').read_bytes()
                replacements[idx]=b[:p]+string_bytes([replacement])
                source_records.append({'originalSHA256':sha(vals[0]),'outputSHA256':sha(replacement),'decision':'replaced decorative unbounded loop'})
            elif ident=='pirates-heaven':
                source_records.append({'originalSHA256':sha(vals[0]),'outputSHA256':sha(vals[0]),'decision':'retained exact reviewed day-night script'})
            else:raise ValueError('unexpected script')
        elif name in CONTENT:
            changed=False
            for k,v in enumerate(vals):
                if not v or v==b'rbxasset://Textures/SpawnLocation.png':continue
                if not v.startswith((b'http://',b'https://',b'rbxassetid://')):raise ValueError('unexpected content reference')
                if name==b'MeshId':
                    if cls!='SpecialMesh':raise ValueError('unexpected mesh class')
                    mesh_indices.setdefault(i,[]).append(k)
                vals[k]=b'';changed=True;removed[cls+'.'+name.decode()]+=1
            if changed:replacements[idx]=b[:p]+string_bytes(vals)
        elif name not in (b'Name',b'TimeOfDay') and any(vals):
            raise ValueError('unreviewed nonempty string property')
    if sum(removed.values())!=expected_remote or sum(map(len,mesh_indices.values()))!=expected_mesh or len(source_records)!=expected_scripts:
        raise ValueError('redaction inventory mismatch')
    # Roblox enum arrays are interleaved big-endian u32; Vector3 floats
    # are interleaved per axis with the IEEE sign bit rotated to the LSB.
    # Replace only remote FileMesh instances with unit-scale Brick meshes.
    for i,indices in mesh_indices.items():
        for prop,value,expected_type,components in [(b'MeshType',6,18,1),(b'Scale',0x7f000000,14,3),(b'Offset',0,14,3)]:
            idx,b,p,typ,count=props[i,prop]
            if typ!=expected_type or len(b)-p!=4*count*components:raise ValueError('unexpected mesh encoding')
            data=bytearray(b[p:])
            for k in indices:
                if prop==b'MeshType' and interleaved_get(data,count,k)!=5:raise ValueError('not FileMesh')
                for axis in range(components):
                    offset=axis*4*count
                    block=data[offset:offset+4*count]
                    interleaved_set(block,count,k,value)
                    data[offset:offset+4*count]=block
            replacements[idx]=b[:p]+data
    result=bytearray(raw[:32])
    for idx,(tag,c,n,res,payload,b) in enumerate(chunks):
        if idx in replacements:
            updated=replacements[idx];result+=struct.pack('<4sIII',tag,0,len(updated),res)+updated
        else:result+=struct.pack('<4sIII',tag,c,n,res)+payload
    result=bytes(result)
    # Reparse output and verify unchanged hierarchy and every nonmodified chunk.
    after,after_classes=parse(result)
    if classes!=after_classes or len(chunks)!=len(after):raise ValueError('changed class inventory')
    for idx,(before,end) in enumerate(zip(chunks,after)):
        if before[0]!=end[0] or end[-1]!=(replacements[idx] if idx in replacements else before[-1]):raise ValueError('unexpected mutation')
        if end[0]==b'PROP':
            b=end[-1];i,p=u32(b,0);name,p=string(b,p);typ=b[p];p+=1
            if name in CONTENT:
                if typ!=1:raise ValueError('unexpected output reference encoding')
                if any(v not in (b'',b'rbxasset://Textures/SpawnLocation.png') for v in string_values(b,p,classes[i][1])):raise ValueError('remote content survived')
    review=audit(result)
    if review['scriptInstances']!=expected_scripts or review['readableNonempty']!=expected_scripts:raise ValueError('script verification')
    if any(review['signals'].get(k,0) for k in ('numeric_require','dynamic_eval','http','asset_loader')):raise ValueError('risky source signal')
    return result,dict(id=ident,sourceSHA256=original_sha,outputSHA256=sha(result),classCounts=dict(classes.values()),remoteReferencesRemoved=dict(removed),fileMeshesReplaced=expected_mesh,sourceDecisions=source_records,verification='exact source hash, unchanged hierarchy and unaffected binary chunks, string content and script audit; Studio runtime pending')

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('archive',type=Path);p.add_argument('output',type=Path);a=p.parse_args()
    dest=a.output/'games/preserved';dest.mkdir(parents=True,exist_ok=True)
    records=[]
    with zipfile.ZipFile(a.archive) as z:
        rows=verified_members(z)
        (dest/'LICENSE').write_bytes(z.read(next(f for path,n,h,f in rows if path=='LICENSE')))
        for path,n,h,f in rows:
            title=Path(path).stem
            if title not in SOURCE:continue
            data,record=sanitize(z.read(f),title)
            target=dest/record['id']/'Game.rbxl';target.parent.mkdir(parents=True,exist_ok=True);target.write_bytes(data)
            record['path']=target.relative_to(a.output).as_posix();record['sourcePath']=path
            records.append(record)
    if len(records)!=3:raise ValueError('missing games')
    (dest/'catalog.json').write_text(json.dumps(dict(games=records,notice='Preserved legacy hierarchy and geometry with explicit script and media changes. Not tested in Studio; not a universal virus-free certification.'),indent=2)+'\n')
    print(f'{len(records)} original binary place derivatives validated')
if __name__=='__main__':main()
