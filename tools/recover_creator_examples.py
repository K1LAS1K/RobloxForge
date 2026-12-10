"""Recover two creator-associated source places by exact input hashes and narrow geometry rules.

The input mirror is not the authenticated upstream distribution. Only selected
primitive map geometry is retained. No original scripts, remote media or rigs.
"""
import argparse, hashlib, json
from pathlib import Path
from recover_modern_games import recover, parse, strs, Builder, check, save, jsonfile, PRIMITIVES, ROOT

SPECS={
    "gravity-controller":dict(source="2020/EgoMoose - Gravity Controller.rbxl",sha="e565e0ff833de6057987c1d78e9aca80bff70a2d11c6c5c3a1e35e24b7685ac6",size=93851,scripts=21,groups={"Ground","Structure","Loop","Tower"},license="gravity-controller",matches={"Maid":"f69f4d5dd72ae68467843696d0efc662e2418285","GravityController":"b4be51109be30b5a463bb5d841f23bda37eefdf3","StateTracker":"f3f90d6ad9dabee35aa2442313577cc32ff74763"}),
    "nexus-battles":dict(source="2021/Nexus Development ( TheNexusAvenger) - Nexus Battles.rbxl",sha="ead17ce85c02328e980f2cf45fdb52f3b96fa964cd83cd4c2cc5045d8a320f50",size=1136030,scripts=255,groups={"Lobby"},license="nexus-battles",matches={"GameTypes":"6fec635c5d8461409c9c8e1ad54ca5408a24e1b6","Armor":"d9d071e214f3ebc573064fb74b5e2182423a6680","FadePart":"a87d17f46f18b19e7c7a07f8007c41f75600cbf7"})
}
def sha(b):return hashlib.sha256(b).hexdigest()
def gitblob(b):return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def match_sources(raw,expected):
    classes,props,ids,parents,names,kinds=parse(raw)
    matched=set()
    for i,(cls,n) in classes.items():
        if cls not in ('Script','LocalScript','ModuleScript'):continue
        t,b=props[i,b'Source']
        if t!=1:raise ValueError('source encoding')
        for r,src in zip(ids[i],strs(b,n)):
            name=names[r]
            if name in expected and gitblob(src.replace(b'\r\n',b'\n'))==expected[name]:matched.add(name)
    if matched!=set(expected):raise ValueError('creator source match failed')
    return sorted(matched)

def build(inputs,output):
    games=output/'games/creator-examples';assets=output/'assets/models/creator-examples'
    game_records=[];models=[]
    for ident,spec in SPECS.items():
        path=inputs/(ident+'.rbxl')
        if path.stat().st_size!=spec['size']:raise ValueError('source size')
        raw=path.read_bytes()
        if sha(raw)!=spec['sha']:raise ValueError('source hash')
        matches=match_sources(raw,spec['matches'])
        groups,scripts,clips,excluded,classes=recover(raw,ident)
        if len(scripts)!=spec['scripts']:raise ValueError('script count')
        world={group:rows for (kind,group),rows in groups.items() if kind=='world' and group in spec['groups']}
        if set(world)!=spec['groups']:raise ValueError('selected group missing')
        count=sum(map(len,world.values()))
        if not 1<=count<=2000:raise ValueError('geometry count')
        b=Builder();w,_=b.item(b.root,'Workspace','Workspace')
        for group,rows in sorted(world.items()):
            g,_=b.item(w,'Folder',group)
            model=Builder();m,_=model.item(model.root,'Model',group)
            for row in rows:
                b.part(g,row);model.part(m,row,True)
            data=model.bytes();c=check(data)
            p=assets/ident/(group.lower()+'.rbxmx')
            save(p,data);models.append(dict(path=p.relative_to(output).as_posix(),sourcePath=spec['source'],sourceSHA256=spec['sha'],group=group,parts=sum(c[k] for k in PRIMITIVES),sha256=sha(data)))
        if not any(r['cls']=='SpawnLocation' for rows in world.values() for r in rows):
            b.spawn(w,(0,3,0))
        code=(ROOT/'games/creator-examples'/ident/'Gameplay.luau').read_text(encoding='utf-8')
        if ident=='nexus-battles':
            code+='\n'+(ROOT/'library/combat/ArenaRuntime.luau').read_text(encoding='utf-8')
        ss,_=b.item(b.root,'ServerScriptService','ServerScriptService')
        _,p=b.item(ss,'Script','Game');b.prop(p,'bool','Disabled','false');b.prop(p,'ProtectedString','Source',code)
        data=b.bytes();c=check(data,code);p=games/ident/'Game.rbxlx';save(p,data)
        jsonfile(p.parent/'script-review.json',scripts)
        license_raw=(ROOT/'library/third-party'/spec['license']/'LICENSE').read_bytes()
        for dest in (games/ident,assets/ident):save(dest/'LICENSE',license_raw)
        game_records.append(dict(id=ident,path=p.relative_to(output).as_posix(),sourcePath=spec['source'],sourceSHA256=spec['sha'],sha256=sha(data),parts=count,scriptInstances=len(scripts),sourceMatches=matches,classes=dict(c),kind='gameplay-adaptation',verification='exact mirror source bytes, creator source module match, fresh allowlisted primitive XML and new script; no Studio test'))
    jsonfile(games/'catalog.json',dict(games=game_records,notice='Creator-associated partial adaptations; no full original code, assets or gameplay; source mirror identity not established against official complete place.'))
    jsonfile(assets/'manifest.json',dict(models=models,notice='Selected primitive groups, original source licenses, no executable or external asset properties.'))
    print(f'{len(game_records)} places; {len(models)} models; {sum(x["parts"] for x in models)} source primitive parts; {sum(x["scriptInstances"] for x in game_records)} original scripts omitted')
if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('inputs',type=Path);p.add_argument('output',type=Path);a=p.parse_args();build(a.inputs,a.output)
