"""Recover four Ruddev source-associated places from a pinned, byte-verified nested ZIP.

Only selected primitive geometry is transferred. Original scripts, external media,
character/cosmetic groups, and the original animation clip are excluded.
"""
import argparse
import collections
import hashlib
import json
import math
from pathlib import Path
import re
import zipfile
from recover_modern_games import parse, strs, recover, Builder, check, save, jsonfile, PRIMITIVES, ROOT

ZIP_SHA='ed1dfa77baa0b182ff1327181d9d23d42faef4efd59d5843d04b04184b62df26'
LICENSE_SHA='d70d62df82b34042946314a75286289c556867890e90573e625e59798ccc9091'
SOURCES={
 'Main Menu.rbxl':('menu','16ebc465a5b77a8cd9780679abc0314d59cad921e89103ff418d5196d161bc36',71,{'Ground'}),
 'Main Game.rbxl':('main','ce8b755888feff190d645c2596b370f30856c4dab5d6a36635986b40d6204fb6',174,{'Map','Lobby','Ocean'}),
 'Test Zone.rbxl':('test','16edfb1f3e51e5498a4abed7781e5480ae128d269a3d7bd8f804adbb02a030a2',198,{'Model','Watchtower','Ground','JumpPad'}),
 'RBR Animation.rbxl':('animation','0fd0195be7f9a530c2996f67201a1a06c63255654757e6a21c99d6662d3695a8',3,{'Ground'}),
}
def sha(b):return hashlib.sha256(b).hexdigest()

def license_text(raw):
    classes,props,ids,parents,names,kinds=parse(raw)
    matches=[]
    for i,(cls,n) in classes.items():
        if cls!='ModuleScript':continue
        t,b=props[i,b'Source']
        if t!=1:raise ValueError('source encoding')
        for ref,source in zip(ids[i],strs(b,n)):
            if names[ref]=='LICENSE' and sha(source)==LICENSE_SHA:
                matches.append(source)
    if len(matches)!=1:raise ValueError('missing embedded creator license')
    return matches[0].decode('utf-8').removeprefix('--[[').removesuffix(']]').strip()+'\n'

def slug(s):return re.sub(r'[^a-z0-9]+','-',s.lower()).strip('-') or 'group'

def build(archive,output):
    if sha(archive.read_bytes())!=ZIP_SHA:raise ValueError('nested ZIP hash mismatch')
    games=output/'games/ruddev';assets=output/'assets/models/ruddev'
    records=[];models=[];lic=None
    with zipfile.ZipFile(archive) as z:
        if len(z.infolist())!=4 or set(z.namelist())!=set(SOURCES):raise ValueError('unexpected nested inventory')
        for name,(ident,h,script_count,allowed) in SOURCES.items():
            raw=z.read(name)
            if sha(raw)!=h:raise ValueError('source hash mismatch')
            if ident in ('main','menu'):
                text=license_text(raw)
                if lic is not None and text!=lic:raise ValueError('license mismatch')
                lic=text
            groups,scripts,clips,excluded,classes=recover(raw,'ruddev-'+ident)
            if len(scripts)!=script_count:raise ValueError('source script count')
            world={g:rows for (kind,g),rows in groups.items() if kind=='world' and g in allowed}
            if set(world)!=allowed:raise ValueError('missing selected group '+str(allowed-set(world)))
            if ident in ('menu','animation'):
                world={'Ground':[r for r in world['Ground'] if r['name']=='Baseplate']}
                if len(world['Ground'])!=1:raise ValueError('unexpected baseplate')
            part_count=sum(map(len,world.values()))
            if not 1<=part_count<=80000:raise ValueError('unexpected geometry count')
            # Spatial groups split at 2,500 parts for convenient standalone import.
            for group,rows in sorted(world.items()):
                bins=collections.defaultdict(list)
                for row in rows:
                    x,y,zpos=row['pos']
                    tile=(math.floor(x/1024),math.floor(zpos/1024)) if group in ('Map','Model') else (0,0)
                    bins[tile].append(row)
                for (x,zpos),rr in sorted(bins.items()):
                    for start in range(0,len(rr),2500):
                        label=f'{ident}-{slug(group)}-{x:+d}-{zpos:+d}-{start//2500+1:02d}'
                        b=Builder();m,_=b.item(b.root,'Model',label)
                        for row in rr[start:start+2500]:b.part(m,row,True)
                        data=b.bytes();counts=check(data)
                        path=assets/ident/(label+'.rbxmx');save(path,data)
                        models.append(dict(path=path.relative_to(output).as_posix(),sourceFile=name,sourceSHA256=h,group=group,parts=sum(counts[k] for k in PRIMITIVES),sha256=sha(data)))
            b=Builder();w,_=b.item(b.root,'Workspace','Workspace')
            for group,rows in world.items():
                m,_=b.item(w,'Folder',group)
                for row in rows:b.part(m,row)
            if ident in ('menu','animation','test'):b.spawn(w,(0,3,0))
            code=(ROOT/'games/ruddev'/ident/'Gameplay.luau').read_text(encoding='utf-8')
            if ident in ('main','test'):code+='\n'+(ROOT/'library/combat/ArenaRuntime.luau').read_text(encoding='utf-8')
            ss,_=b.item(b.root,'ServerScriptService','ServerScriptService')
            _,p=b.item(ss,'Script','Game');b.prop(p,'bool','Disabled','false');b.prop(p,'ProtectedString','Source',code)
            data=b.bytes()
            if len(data)>85_000_000:raise ValueError('place payload too large')
            # Drop the constructed tree before parsing large outputs again.
            del b
            counts=check(data,code)
            path=games/ident/'Game.rbxlx';save(path,data)
            jsonfile(path.parent/'script-review.json',scripts)
            records.append(dict(id='ruddev-'+ident,sourceFile=name,sourceSHA256=h,path=path.relative_to(output).as_posix(),sha256=sha(data),parts=part_count,classes=dict(counts),scriptInstances=len(scripts),selectedGroups=sorted(world),kind='gameplay-adaptation',originalKeyframeSequences=len(clips),excludedPrimitiveCounts=excluded,verification='exact input bytes, selected primitive reconstruction, embedded new local code, no Studio runtime test'))
    if len(records)!=4 or sum(r['scriptInstances'] for r in records)!=446 or lic is None:raise ValueError('inventory mismatch')
    for dest in (games,assets):save(dest/'LICENSE-RUDIMENTALITY.txt',lic.encode())
    jsonfile(games/'catalog.json',dict(games=records,sourceZipSHA256=ZIP_SHA,permission='Creator public release 2019-08-29; embedded MIT notice found in menu and main; exact direct creator snapshot identity not independently confirmed; original external media and animation not shipped.',notice='Original gameplay is not restored in full. Main/test use an authored arena above recovered geometry. Menu/animation use original baseplate plus new local demo code. Studio pending.'))
    jsonfile(assets/'manifest.json',dict(models=models,notice='Selected anchored primitive geometry only; no external meshes, terrain, original executable source, original clips or audio. Source permission and limitations in games/ruddev/README.md.'))
    print(f'{len(records)} places, {len(models)} model files, {sum(m["parts"] for m in models)} source parts, 446 original script slots inventoried and omitted',flush=True)
if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('archive',type=Path);p.add_argument('output',type=Path);a=p.parse_args();build(a.archive,a.output)
