"""Create static primitive assets from the verified MIT legacy level archive."""
import argparse
import collections
import hashlib
import json
from pathlib import Path, PurePosixPath
import re
import xml.etree.ElementTree as ET
import zipfile
from extract_geometry import reconstruct

CONTENT_MANIFEST = '151522de195ef29d5c03ac276006de8c4740e2cb84455f679c823796f8fddfbd'
EXCLUDE = {'Humanoid','Tool','MeshPart','WedgePart','TrussPart','CornerWedgePart','Seat','VehicleSeat','UnionOperation','SpawnLocation','SpecialMesh','FileMesh','CylinderMesh','BlockMesh','NegateOperation','PartOperation','CharacterMesh','SkinnedMeshPart'}
SCRIPT_CLASSES = {'Script','LocalScript','ModuleScript'}
SIGNALS = {'dynamic_eval': r'\bloadstring\s*\(', 'numeric_require': r'\brequire\s*\(\s*\d+', 'http': r'\bHttpService\b|\bHttpGet\b|\bHttpPost\b', 'asset_loading': r'\bInsertService\b|\bLoadAsset\b|\bGetObjects\b', 'legacy_physics':r'\bBody(?:Position|Velocity|Gyro|Force|Thrust)\b', 'contact':r'\bTouched\b'}

def verified_members(z):
    rows=[]; seen=set(); total=0
    for f in z.infolist():
        if f.is_dir(): continue
        _,sep,rel=f.filename.partition('/')
        p=PurePosixPath(rel)
        if not sep or p.is_absolute() or '..' in p.parts or '\\' in rel or str(p)!=rel or rel in seen:
            raise ValueError('invalid archive path')
        seen.add(rel);total+=f.file_size
        if total>12141720 or len(seen)>35: raise ValueError('archive bounds')
        with z.open(f) as fh: h=hashlib.file_digest(fh,'sha256').hexdigest()
        rows.append((rel,f.file_size,h,f))
    digest=hashlib.sha256(''.join(f'{p}\t{n}\t{h}\n' for p,n,h,_ in sorted(rows)).encode()).hexdigest()
    if digest!=CONTENT_MANIFEST or len(rows)!=35 or total!=12141720: raise ValueError('source manifest mismatch')
    return sorted(rows)

def read_xml(raw):
    if raw.startswith(b'<roblox!'): return None, False
    if b'<!DOCTYPE' in raw.upper() or b'<!ENTITY' in raw.upper():raise ValueError('unsafe XML declaration')
    try:return ET.fromstring(raw),False
    except ET.ParseError:
        def fix(m):
            n=int(m[1] or m[2],16 if m[1] else 10)
            return b'&#65533;' if n not in (9,10,13) and (n<32 or 0xd800<=n<=0xdfff or n>0x10ffff or n in (0xfffe,0xffff)) else m[0]
        return ET.fromstring(re.sub(rb'&#(?:x([0-9a-fA-F]+)|([0-9]+));',fix,raw)),True)

def geometry_key(data):
    root=ET.fromstring(data)
    items=list(root.iter('Item'))
    if len(items)<2 or items[0].get('class')!='Model' or any(i.get('class')!='Part' for i in items[1:]):raise ValueError('nonprimitive output')
    allowed={'Name','Anchored','CanCollide','CanTouch','size','CFrame','BrickColor','shape'}
    geom=[]
    for i in items[1:]:
        props=i.find('Properties')
        if any(p.get('name') not in allowed or p.tag in {'Ref','Content','ProtectedString','BinaryString'} for p in props):raise ValueError('unexpected output property')
        if props.findtext('bool[@name="CanTouch"]')!='false':raise ValueError('touch enabled')
        geom.append(tuple(ET.tostring(p,encoding='unicode') for p in props if p.get('name') not in {'Name'}))
    return hashlib.sha256(json.dumps(sorted(geom),separators=(',',':')).encode()).hexdigest()

def slug(s):return (re.sub(r'[^a-z0-9]+','-',s.casefold()).strip('-') or 'model')[:55]

def generate(archive,output):
    output.mkdir(parents=True,exist_ok=True)
    models=[]; skipped=[]; duplicates=[]; seen={}; coverage=[]
    with zipfile.ZipFile(archive) as z:
        rows=verified_members(z)
        license_raw=z.read(next(f for p,n,h,f in rows if p=='LICENSE'))
        if b'Copyright (c) 2020 Roblox Corporation' not in license_raw: raise ValueError('license mismatch')
        for rel,n,h,info in rows:
            if not rel.lower().endswith(('.rbxl','.rbxlx')):continue
            raw=z.read(info);root,repaired=read_xml(raw)
            if root is None:coverage.append({'place':rel,'status':'binary; not handled by this extractor'});continue
            if root.tag!='roblox':raise ValueError('not Roblox XML')
            normalized=ET.tostring(root,encoding='utf-8');counts=collections.Counter(); candidates=0
            for m in root.iter('Item'):
                if m.get('class')!='Model':continue
                name=m.findtext('./Properties/string[@name="Name"]') or 'Model'
                index=counts[name];counts[name]+=1
                descendants=list(m.iter('Item'))[1:];classes=collections.Counter(x.get('class') for x in descendants)
                if not 3<=classes['Part']<=500 or set(classes)&EXCLUDE:continue
                candidates+=1
                source={'place':rel,'model':name,'index':index,'sourceFileSHA256':h}
                try:
                    data,report=reconstruct(normalized,name,index)
                    key=geometry_key(data)
                except (ValueError,AttributeError,TypeError) as e:
                    skipped.append({'source':source,'reason':str(e)});continue
                if key in seen:
                    duplicates.append({'source':source,'sameGeometryAs':seen[key]});continue
                ident=slug(PurePosixPath(rel).stem)+'-'+slug(name)+'-'+key[:12]
                path=ident+'.rbxmx'
                removed=collections.Counter()
                flags=collections.Counter()
                for obj in descendants:
                    cls=obj.get('class')
                    if cls not in {'Model','Part'}:removed[cls]+=1
                    if cls in SCRIPT_CLASSES:
                        source_text=next((p.text or '' for p in obj.findall('./Properties/*') if p.get('name')=='Source'),'')
                        flags.update(k for k,v in SIGNALS.items() if re.search(v,source_text,re.I))
                dest=output/path;dest.write_bytes(data)
                seen[key]=path
                models.append({'id':ident,'path':path,'source':source,'partCount':report['parts'],'excludedClasses':dict(removed),'removedScriptSignals':dict(flags),'geometrySHA256':key,'sha256':hashlib.sha256(data).hexdigest(),'license':'MIT (Roblox Corporation 2020)','verification':'allowlisted structural reconstruction; Studio import pending'})
            coverage.append({'place':rel,'status':'XML reviewed','models':sum(counts.values()),'candidates':candidates,'repairedInvalidCharacterReferences':repaired})
        (output/'LICENSE').write_bytes(license_raw)
    report={'schemaVersion':1,'source':'Old-Open-Source-Levels-master.zip','sourceManifestSHA256':CONTENT_MANIFEST,'models':models,'duplicateCandidates':duplicates,'skippedCandidates':skipped,'placeCoverage':coverage,'notice':'Geometry only. Original gameplay, textures, scripts, joints, surface behavior, and metadata not included. Anchored, collidable, touch disabled. Some candidates may overlap earlier hand-curated models; internal deduplication only. No safety or runtime claims about original games.'}
    (output/'manifest.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
    (output/'README.md').write_text('# Historical primitive model pack\n\n'+str(len(models))+' locally stored reconstructed .rbxmx models from the verified MIT-licensed historical Roblox levels archive, copyright (c) 2020 Roblox Corporation. See LICENSE and manifest.json for exact source, part counts, excluded classes, hash, and duplicate mapping. No scripts or external asset references in outputs. Original model function is not preserved; inspect geometry and collisions in Studio before using.\n',encoding='utf-8')
    print(f'{len(models)} models, {sum(m["partCount"] for m in models)} parts, {len(duplicates)} duplicate candidates, {len(skipped)} rejected candidates; {sum(x["status"]=="XML reviewed" for x in coverage)} XML places')
    return report

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('archive',type=Path);p.add_argument('output',type=Path);a=p.parse_args();generate(a.archive,a.output)
