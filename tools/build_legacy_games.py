"""Reconstruct four standalone historical game adaptations from the exact MIT archive.
No original executable source, references, or opaque objects are transferred.
"""
import argparse
import collections
import hashlib
import json
import math
from pathlib import Path
import random
import xml.etree.ElementTree as E
import zipfile
from bulk_geometry import verified_members, read_xml
from extract_geometry import values, property_node, vector_node, AXES, ROT

ROOT=Path(__file__).resolve().parents[1]
IDENTITY=[1,0,0,0,1,0,0,0,1]
GEOMETRY={'Part','WedgePart'}
SCRIPT_CLASSES={'Script','LocalScript','ModuleScript'}
ALLOWED={'Name','Anchored','CanCollide','CanTouch','Transparency','BrickColor','shape','size','CFrame','Neutral','Duration','Disabled','Source'}
class Builder:
    def __init__(self):
        self.root=E.Element('roblox',version='4')
        self.n=0
    def item(self,parent,cls,name):
        self.n+=1
        obj=E.SubElement(parent,'Item',{'class':cls,'referent':f'RBX{self.n}'})
        props=E.SubElement(obj,'Properties')
        property_node(props,'string','Name',name)
        return obj,props
    def primitive(self,parent,name,size,pos,rot=IDENTITY,brick=194,shape=1,collide=True,transparency=0,cls='Part'):
        obj,p=self.item(parent,cls,name)
        for k,v in [('Anchored',True),('CanCollide',collide),('CanTouch',False)]:
            property_node(p,'bool',k,str(v).lower())
        vector_node(p,'Vector3','size',AXES,size)
        vector_node(p,'CoordinateFrame','CFrame',AXES+ROT,pos+rot)
        property_node(p,'int','BrickColor',brick)
        property_node(p,'float','Transparency',transparency)
        if cls=='Part': property_node(p,'token','shape',shape)
        if cls=='SpawnLocation':
            property_node(p,'bool','Neutral','true')
            property_node(p,'int','Duration',0)
        return obj
    def spawn(self,workspace,pos):
        return self.primitive(workspace,'SpawnLocation',[6,1,6],pos,brick=37,cls='SpawnLocation')
    def bytes(self):
        return E.tostring(self.root,encoding='utf-8')

def model(root,service,name):
    return next(i for i in root.find(f'./Item[@class="{service}"]').findall('Item') if i.findtext('./Properties/string[@name="Name"]')==name)

def geometry(container):
    def walk(i):
        for child in i.findall('Item'):
            cls=child.get('class')
            if cls in GEOMETRY:
                yield child
                yield from walk(child)
            elif cls=='Model':
                yield from walk(child)
    rows=[]
    for i in walk(container):
        p=i.find('Properties')
        size_prop=p.find('Vector3[@name="size"]')
        if size_prop is None:size_prop=p.find('Vector3[@name="Size"]')
        size=values(size_prop,AXES)
        if not all(0 < n <= 2048 for n in size):raise ValueError('invalid size')
        cf=values(p.find('CoordinateFrame[@name="CFrame"]'),AXES+ROT)
        rot=cf[3:]
        for a in range(3):
            for b in range(3):
                if abs(sum(rot[a*3+k]*rot[b*3+k] for k in range(3))-(a==b))>.02:raise ValueError('invalid rotation')
        det=rot[0]*(rot[4]*rot[8]-rot[5]*rot[7])-rot[1]*(rot[3]*rot[8]-rot[5]*rot[6])+rot[2]*(rot[3]*rot[7]-rot[4]*rot[6])
        if abs(det-1)>.02:raise ValueError('invalid determinant')
        shape=int(p.findtext('token[@name="shape"]','1'))
        brick=int(p.findtext('int[@name="BrickColor"]','194'))
        tr=float(p.findtext('float[@name="Transparency"]','0'))
        if not (0<=brick<=65535 and shape in (0,1,2) and math.isfinite(tr) and 0<=tr<=1):raise ValueError('invalid appearance')
        rows.append(dict(cls=i.get('class'),size=size,pos=cf[:3],rot=rot,brick=brick,shape=shape,collide=p.findtext('bool[@name="CanCollide"]','true')=='true',transparency=tr))
    return rows

def normalized(rows):
    if not rows:raise ValueError('no geometry')
    bounds=[]
    for axis in range(3):
        ext=[sum(abs(r['rot'][axis*3+k])*r['size'][k]/2 for k in range(3)) for r in rows]
        bounds.append((min(r['pos'][axis]-e for r,e in zip(rows,ext)),max(r['pos'][axis]+e for r,e in zip(rows,ext))))
    origin=[sum(bounds[0])/2,bounds[1][0],sum(bounds[2])/2]
    return [{**r,'pos':[p-o for p,o in zip(r['pos'],origin)]} for r in rows]

def emit(b,parent,name,rows,offset=(0,0,0)):
    m,_=b.item(parent,'Model',name)
    for i,r in enumerate(rows):
        b.primitive(m,'Part'+str(i+1),r['size'],[x+d for x,d in zip(r['pos'],offset)],r['rot'],r['brick'],r['shape'],r['collide'],r['transparency'],r['cls'])
    return m

def safe_check(data,expected_script=None):
    root=E.fromstring(data)
    objects=list(root.iter('Item'))
    classes=collections.Counter(i.get('class') for i in objects)
    allowed={'Workspace','ServerScriptService','Model','Folder','Part','WedgePart','SpawnLocation','Script'}
    if set(classes)-allowed:raise ValueError('nonallowlisted instance')
    if len({i.get('referent') for i in objects})!=len(objects):raise ValueError('duplicate referent')
    scripts=[i for i in objects if i.get('class')=='Script']
    if expected_script is None:
        if scripts:raise ValueError('script in geometry')
    elif len(scripts)!=1 or scripts[0].findtext('./Properties/ProtectedString[@name="Source"]')!=expected_script:
        raise ValueError('unexpected script')
    for i in objects:
        for p in i.findall('./Properties/*'):
            if p.get('name') not in ALLOWED or p.tag in ('Ref','Content','BinaryString'):raise ValueError('unexpected property')
            if p.tag=='ProtectedString' and (i.get('class')!='Script' or p.get('name')!='Source'):raise ValueError('unexpected source')
    return dict(classes)

def build(archive,output):
    games=output/'games/legacy'
    assets=output/'assets/models/game-restorations'
    assets.mkdir(parents=True,exist_ok=True)
    records=[]; models=[]
    with zipfile.ZipFile(archive) as z:
        members=verified_members(z)
        sources={}
        for rel,n,h,info in members:
            if rel.endswith(('Crossroads.rbxl','Dodge Stuff.rbxl','Astroland.rbxl','Zombie Murder - Random Level Gen.rbxl')):
                root,repaired=read_xml(z.read(info))
                if root is None:raise ValueError('expected XML')
                sources[Path(rel).stem]=(rel,h,root,repaired)
        license_raw=z.read(next(info for rel,n,h,info in members if rel=='LICENSE'))
        for dest in (games,assets):
            dest.mkdir(parents=True,exist_ok=True);(dest/'LICENSE').write_bytes(license_raw)
        def export(name,rows,source,selection):
            b=Builder();emit(b,b.root,name,rows);raw=b.bytes();classes=safe_check(raw)
            path=assets/(name+'.rbxmx');path.write_bytes(raw)
            models.append(dict(path=path.relative_to(output).as_posix(),source=source,selection=selection,parts=classes.get('Part',0)+classes.get('WedgePart',0),sha256=hashlib.sha256(raw).hexdigest(),license='MIT (Roblox Corporation 2020)'))
        for id,title in [('crossroads-arena','Crossroads'),('dodge-stuff','Dodge Stuff'),('astroland','Astroland'),('zombie-murder','Zombie Murder - Random Level Gen')]:
            rel,h,root,repaired=sources[title];source=dict(path=rel,sha256=h)
            b=Builder();w,_=b.item(b.root,'Workspace','Workspace')
            if id=='crossroads-arena':
                workspace=root.find('./Item[@class="Workspace"]')
                rows=geometry(workspace);emit(b,w,'HistoricMap',rows);export('crossroads-map',rows,source,'Workspace Part and WedgePart geometry')
                for i in workspace.findall('Item'):
                    if i.get('class')=='SpawnLocation' and i.findtext('./Properties/string[@name="Name"]')=='SpawnLocation':
                        pos=values(i.find('./Properties/CoordinateFrame[@name="CFrame"]'),AXES);b.spawn(w,pos)
                points,_=b.item(w,'Folder','ControlPoints')
                for k,color in enumerate(('Red','Blue','Green','Black'),1):
                    rows=geometry(model(root,'Workspace','TeamBeacon '+color));pos=rows[0]['pos'].copy();pos[1]+=3
                    b.primitive(points,f'Point{k}',[5,5,5],pos,brick=37,shape=0,collide=False,transparency=0.15)
            elif id=='dodge-stuff':
                for name,label in [('Stuff','dodge-stuff-props'),('Model','dodge-stuff-large-prop')]:
                    rows=normalized(geometry(model(root,'Workspace',name)));export(label,rows,source,'Workspace.'+name)
                    if name=='Stuff':emit(b,w,'HistoricProp',rows,(75,0,24))
                b.primitive(w,'StartGround',[90,2,28],[0,-1,-10],brick=194)
                for step in range(30):
                    b.primitive(w,'Slope'+str(step),[80,2,4.2],[0,step,step*4+2],brick=194 if step%2==0 else 199)
                b.primitive(w,'Finish',[80,2,12],[0,30,126],brick=37);b.spawn(w,[0,1,-6])
            elif id=='astroland':
                # Source Lighting.Meteor is a primitive with a legacy BodyVelocity; extract only primitive properties.
                light=root.find('./Item[@class="Lighting"]')
                rows=normalized(geometry(light));export('astroland-meteor',rows,source,'Lighting.Meteor primitive')
                b.primitive(w,'GraniteGround',[180,4,180],[0,-2,0],brick=199)
                b.spawn(w,[0,1,0])
            else:
                tiles={}
                for name in ('Grass','Trees','Tower'):
                    rows=normalized(geometry(model(root,'Lighting',name)));tiles[name]=rows
                    export('zombie-'+name.lower(),rows,source,'Lighting.'+name)
                rng=random.Random(42);towers=0
                for x in range(-2,3):
                    for z in range(-2,3):
                        r=rng.random();kind='Trees' if r<.40 else 'Tower' if r<.46 and towers<2 else 'Grass'
                        if x==z==0:kind='Grass'
                        if kind=='Tower':towers+=1
                        emit(b,w,f'{kind}_{x}_{z}',tiles[kind],(x*64,-1.2,z*64))
                b.spawn(w,[0,1,0])
            ss,_=b.item(b.root,'ServerScriptService','ServerScriptService')
            script,p=b.item(ss,'Script','Game')
            code=(ROOT/'games/legacy/common.luau').read_text(encoding='utf-8')+'\n'+(ROOT/'games/legacy'/id/'Gameplay.luau').read_text(encoding='utf-8')
            property_node(p,'bool','Disabled','false');property_node(p,'ProtectedString','Source',code)
            raw=b.bytes();classes=safe_check(raw,code)
            if not classes.get('SpawnLocation') or classes.get('Script')!=1:raise ValueError('missing game components')
            dest=games/id;dest.mkdir(parents=True,exist_ok=True)
            path=dest/'Game.rbxlx';path.write_bytes(raw)
            records.append(dict(id=id,path=path.relative_to(output).as_posix(),source=source,originalScriptsRemoved=sum(1 for i in root.iter('Item') if i.get('class') in SCRIPT_CLASSES),invalidXMLCharacterRepair=repaired,classes=classes,sha256=hashlib.sha256(raw).hexdigest(),gameplay='original adaptation',verification='structure and exact embedded new source checked; Studio runtime pending'))
    (assets/'manifest.json').write_text(json.dumps(dict(models=models),indent=2)+'\n')
    (assets/'README.md').write_text('# Standalone game restoration geometry\n\nActual independent .rbxmx models from verified MIT historical source. See manifest.json and LICENSE. No original code or external assets; all parts anchored, original collisions retained, touch disabled. Reconstructed geometry, not full original visuals. Studio import pending.\n')
    (output/'games/catalog.json').write_text(json.dumps(dict(schemaVersion=1,games=records,notice='Independent adaptations, not identical originals. No original script execution. Studio runtime pending.'),indent=2)+'\n')
    print(f'{len(records)} standalone places, {len(models)} independent models; structure verified')
    return records,models

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('archive',type=Path);p.add_argument('output',type=Path);a=p.parse_args();build(a.archive,a.output)
