"""Offline asset-ID references from Roblox binary/XML places in ZIPs; no downloads."""
import zipfile,collections,sys,struct,re,xml.etree.ElementTree as ET,json
from pathlib import Path
from review_binary import decompress,u32,string,MAX_CHUNK,MAX_TOTAL
PAT=re.compile(rb'(?:rbxassetid://|https?://(?:www\.)?roblox\.com/asset/\?id=|https?://assetdelivery\.roblox\.com/v1/asset/\?id=)([0-9]{1,20})',re.I)
PROPS={'Texture','TextureID','TextureId','MeshId','MeshID','SoundId','AnimationId','Image','ImageId','ShirtTemplate','PantsTemplate','Graphic','Video','SkyboxBk','SkyboxDn','SkyboxFt','SkyboxLf','SkyboxRt','SkyboxUp','ColorMap','NormalMap','MetalnessMap','RoughnessMap','Source'}
def binary(raw):
    classes={}; props=[]; off=32; total=0
    while off<len(raw):
        tag,c,n,_=struct.unpack_from('<4sIII',raw,off);off+=16; size=c or n;total+=n
        if n>MAX_CHUNK or total>MAX_TOTAL or size>len(raw)-off:raise ValueError('chunk bounds')
        data=raw[off:off+size];off+=size
        if tag==b'END\0':break
        if tag not in (b'INST',b'PROP'):continue
        b=decompress(data,n) if c else data
        ident,p=u32(b,0);name,p=string(b,p);name=name.decode('utf8','replace')
        if tag==b'INST':count,_=u32(b,p+1);classes[ident]=(name,count)
        elif name in PROPS and p<len(b) and b[p]==1:props.append((ident,name,b,p+1))
    for ident,name,b,p in props:
        cls,count=classes[ident]
        if count>(len(b)-p)//4:raise ValueError('bad string count')
        for _ in range(count):
            s,p=string(b,p)
            for m in PAT.finditer(s):yield cls,name,m[1].decode()
def xml(raw):
    if b'<!DOCTYPE' in raw.upper() or b'<!ENTITY' in raw.upper():raise ValueError('unsafe XML declaration')
    try:root=ET.fromstring(raw)
    except ET.ParseError:
        def repair(m):
            n=int(m[1] or m[2],16 if m[1] else 10)
            return b'&#65533;' if n not in (9,10,13) and (n<32 or 0xd800<=n<=0xdfff or n>0x10ffff or n in (0xfffe,0xffff)) else m[0]
        root=ET.fromstring(re.sub(rb'&#(?:x([0-9a-fA-F]+)|([0-9]+));',repair,raw))
    for item in root.iter('Item'):
        cls=item.get('class','unknown')
        for p in item.findall('./Properties/*'):
            name=p.get('name')
            if name in PROPS:
                for m in PAT.finditer(''.join(p.itertext()).encode()):yield cls,name,m[1].decode()
def scan(archives):
    agg=collections.defaultdict(lambda: {'uses':collections.Counter(),'places':set()});summ=[];errors=[]
    for archive in archives:
        with zipfile.ZipFile(archive) as z:
            for info in z.infolist():
                if not info.filename.lower().endswith(('.rbxl','.rbxlx')):continue
                path=Path(archive).name+'/'+info.filename
                try:
                    if info.file_size>MAX_CHUNK:raise ValueError('place exceeds size limit')
                    with z.open(info) as f:raw=f.read(MAX_CHUNK+1)
                    if len(raw)>MAX_CHUNK:raise ValueError('place exceeds size limit')
                    matches=collections.Counter((binary if raw.startswith(b'<roblox!') else xml)(raw))
                    for (cls,prop,id),count in matches.items():
                        a=agg[id];a['uses'][cls+'.'+prop]+=count;a['places'].add(path)
                    summ.append([path,sum(matches.values()),len({k[2] for k in matches})])
                except Exception as e:errors.append([path,str(e)])
    return {'places':summ,'errors':errors,'assets':[{'id':k,'uses':dict(v['uses']),'placeCount':len(v['places']),'examplePlace':min(v['places'])} for k,v in sorted(agg.items(),key=lambda x:(-len(x[1]['places']),x[0]))]}
if __name__=='__main__':
    if len(sys.argv)<2:raise SystemExit('usage: asset_scan.py archive.zip [archive.zip ...]')
    print(json.dumps(scan(sys.argv[1:]),separators=(',',':')))
