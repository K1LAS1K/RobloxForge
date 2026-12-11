"""Verify packed creator-release geometry manifests and XML without running game code."""
import hashlib,json,re,struct
from pathlib import Path
from xml.etree import ElementTree as ET
ROOT=Path(__file__).resolve().parents[1]
def read(p):return json.loads((ROOT/p).read_text(encoding="utf-8"))
def pack(parts, rotated=False):
    fmt="<6i4B" if rotated else "<6i3B"
    return b"".join(struct.pack(fmt,*(round(float(x)*1000) for x in p[1:7]),*p[7:11 if rotated else 10]) for p in parts)
def fnv(data):
    h=2166136261
    for b in data:h=((h^b)*16777619)&0xffffffff
    return h
def require(condition,message):
    if not condition:raise ValueError(message)
def check(m):
    geometry=read(str(Path(m["path"]).parent/"geometry.json"))
    parts=geometry["parts"]
    require(len(parts)==m["sourcePartsRetained"],"geometry count")
    require(geometry["sourceSHA256"]==m["sourceSHA256"],"source hash")
    rotated="rotationMatrices" in geometry
    data=pack(parts,rotated)
    expected=m["rotationGeometryPackedSHA256"] if rotated else m["geometryPackedSHA256"]
    require(hashlib.sha256(data).hexdigest()==geometry["packedGeometrySHA256"]==expected,"geometry SHA-256")
    require(fnv(data)==geometry["packedGeometryFNV1a"],"geometry fingerprint")
    tree=ET.parse(ROOT/m["path"]).getroot()
    instances=list(tree.iter("Item"))
    require(all(x.attrib["class"] in {"Workspace","Model","Part","SpawnLocation","ServerScriptService","Script","StarterPlayer","StarterPlayerScripts","LocalScript"} for x in instances),"unexpected instance")
    blocks=[x for x in instances if x.attrib["class"]=="Part"]
    require(len(blocks)==len(parts),"XML block count")
    for node,row in zip(blocks,parts):
        p=node.find("Properties")
        def get(tag,name):return p.find(f"{tag}[@name='{name}']")
        require(get("string","Name").text==row[0],"name")
        require(get("bool","Anchored").text==get("bool","CanCollide").text=="true","part flags")
        cf=get("CoordinateFrame","CFrame");size=get("Vector3","size")
        require([float(cf.find(a).text) for a in "XYZ"]==row[1:4],"position")
        require([float(size.find(a).text) for a in "XYZ"]==row[4:7],"size")
        require([float(cf.find(f"R{i}{j}").text) for i in range(3) for j in range(3)]==(geometry["rotationMatrices"][row[10]] if rotated else [1,0,0,0,1,0,0,0,1]),"rotation")
        require(int(get("Color3uint8","Color3uint8").text)==0xff000000+row[7]*65536+row[8]*256+row[9],"color")
        require(get("token","shape").text=="1","shape")
    scripts=[x for x in instances if x.attrib["class"]=="Script"]
    require(len(scripts)==1,"script count")
    src=scripts[0].find("Properties/ProtectedString[@name='Source']").text
    require(src==(ROOT/m["serverSource"]).read_text(encoding="utf-8"),"source embedding")
    require(not re.search(r"loadstring\s*\(|\brequire\s*\(|HttpService|DataStoreService|MarketplaceService|TeleportService|rbxassetid://",src),"prohibited capability")
    clients=[x for x in instances if x.attrib["class"]=="LocalScript"]
    require(len(clients)==int(bool(m.get("clientSource"))),"client script count")
    if clients:
        src=clients[0].find("Properties/ProtectedString[@name='Source']").text
        require(src==(ROOT/m["clientSource"]).read_text(encoding="utf-8"),"client embedding")
        require(not re.search(r"loadstring\s*\(|\brequire\s*\(|HttpService|DataStoreService|MarketplaceService|TeleportService|rbxassetid://",src),"prohibited client capability")
    return len(parts)
def main():
    entries=[m for name in ("gamerkreep","community-releases") for m in read(f"games/{name}/catalog.json")["games"] if "geometryPackedSHA256" in m or "rotationGeometryPackedSHA256" in m]
    for m in entries:print(m["id"],check(m),"source blocks verified; Studio pending")
if __name__=="__main__":main()
