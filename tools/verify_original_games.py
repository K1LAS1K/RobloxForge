"""Verify the original place payloads match the checked-in source and contain no opaque objects."""
import json
import re
from pathlib import Path
import xml.etree.ElementTree as ET

ROOT=Path(__file__).resolve().parents[1]
def transform(source,name):
    source=re.sub(r'^--!strict\n','',source)
    source=re.sub(r'^export type ','type ',source,flags=re.M)
    source=re.sub(r'\bState\b',name+'State',source)
    return re.sub(r'\nreturn (Quiz|Craft|Quest|T|W)\n$','\n',source)

def verify():
    cat=json.loads((ROOT/'games/original/catalog.json').read_text())
    assert len(cat['games'])>=2
    for g in cat['games']:
        data=(ROOT/g['path']).read_bytes()
        assert b'<!DOCTYPE' not in data.upper() and b'<!ENTITY' not in data.upper()
        root=ET.fromstring(data)
        items=list(root.iter('Item'))
        assert root.tag=='roblox'
        assert len({i.get('referent') for i in items})==len(items)
        assert {i.get('class') for i in items}<={'Workspace','Folder','Part','SpawnLocation','ServerScriptService','Script'}
        source=[i.findtext('./Properties/ProtectedString[@name="Source"]') for i in items if i.get('class')=='Script']
        expected='\n'.join(transform((ROOT/p).read_text(),Path(p).stem) for p in g['modules'])+'\n'+(ROOT/g['body']).read_text()
        assert source==[expected],g['path']
        assert not any(p.tag in ('Content','Ref','BinaryString') for i in items for p in i.findall('./Properties/*'))
        assert not re.search(r'\b(loadstring|HttpService|InsertService|DataStoreService|MarketplaceService)\b|\brequire\s*\(\s*\d+',expected)
        assert any(i.get('class')=='SpawnLocation' for i in items)
        print(g['path'],': source equality and structure OK')
    manifest=json.loads((ROOT/'assets/manifest.json').read_text())
    for a in manifest['assets']:
        if not a['path'].startswith(('assets/models/workshop/','assets/models/genre-props/')):continue
        root=ET.parse(ROOT/a['path']).getroot()
        items=list(root.iter('Item'))
        assert {i.get('class') for i in items}=={'Model','Part'}
        assert sum(i.get('class')=='Part' for i in items)==a['partCount']
        assert all(p.tag not in ('Ref','Content','ProtectedString','BinaryString') for i in items for p in i.findall('./Properties/*'))
        print(a['path'],': static model structure OK')
    registry=json.loads((ROOT/'registry.json').read_text())
    assert len({m['id'] for m in registry['modules']})==len(registry['modules'])
    for m in registry['modules']:
        assert (ROOT/m['path']).is_file(),m['path']
        if 'test' in m:assert (ROOT/m['test']).is_file(),m['test']
    print(len(registry['modules']),'module paths verified')
if __name__=='__main__':verify()
