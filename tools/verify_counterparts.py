"""Check XML structure, exact source embedding and separate source accounting."""
import argparse,hashlib,json,re,zipfile
from pathlib import Path
from xml.etree import ElementTree as ET
ROOT=Path(__file__).resolve().parents[1]
catalog=json.loads((ROOT/"games/counterparts/catalog.json").read_text())
rows={r["id"]:r for name in ("uncopylocked-library","additive-game") for r in json.loads((ROOT/f"games/intake/{name}.json").read_text())["entries"]}
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument("--archive",type=Path,help="Optional original historical ZIP for exact source hash validation")
args=parser.parse_args()
archive=zipfile.ZipFile(args.archive) if args.archive else None
if archive and archive.comment.decode("ascii")!="c2399c10ce929d0dee8b881645b9943ea67b2b1c":raise ValueError("source revision mismatch")
seen=set()
for m in catalog["games"]:
    assert m["sourceId"] not in seen
    seen.add(m["sourceId"])
    row=rows[m["sourceId"]]
    assert row["path"]==m["sourcePath"] and not row["release"].get("path")
    if archive and m["sourceId"].startswith("uncopylocked-library:"):
        matches=[i for i in archive.infolist() if i.filename.split("/",1)[-1]==m["sourcePath"]]
        assert len(matches)==1 and matches[0].file_size<100_000_000
        assert hashlib.sha256(archive.read(matches[0])).hexdigest()==m["sourceSHA256"],m["sourcePath"]
    tree=ET.parse(ROOT/m["path"]).getroot()
    assert tree.tag=="roblox"
    expected={"Script":(ROOT/m["serverSource"]).read_text()}
    if m.get("clientSource"):expected["LocalScript"]=(ROOT/m["clientSource"]).read_text()
    actual={}
    for node in tree.iter("Item"):
        cls=node.attrib["class"]
        assert cls in {"Workspace","Part","SpawnLocation","ServerScriptService","Script","StarterPlayer","StarterPlayerScripts","LocalScript"}
        if cls in expected:
            assert cls not in actual
            text=node.find("Properties/ProtectedString[@name='Source']").text
            assert not re.search(r"loadstring\s*\(|require\s*\(\s*\d|HttpService|DataStoreService|MarketplaceService|rbxassetid://",text)
            actual[cls]=text
    assert expected==actual,m["id"]
    print(m["id"],"XML and embedded source verified; Studio pending")
idx=json.loads((ROOT/"games/intake/index.json").read_text())
assert len(seen)==idx["independentCounterpartEntries"]
assert idx["representedSourceEntries"]+len(seen)==idx["sourceEntriesWithDerivativeOrCounterpart"]
assert idx["totalPlaceEntries"]-idx["sourceEntriesWithDerivativeOrCounterpart"]==idx["entriesWithoutDerivativeOrCounterpart"]

if archive:archive.close()
