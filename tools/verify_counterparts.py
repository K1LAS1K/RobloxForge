"""Check XML structure, exact source embedding and separate source accounting."""
import json,re
from pathlib import Path
from xml.etree import ElementTree as ET
ROOT=Path(__file__).resolve().parents[1]
catalog=json.loads((ROOT/"games/counterparts/catalog.json").read_text())
rows={r["id"]:r for r in json.loads((ROOT/"games/intake/uncopylocked-library.json").read_text())["entries"]}
seen=set()
for m in catalog["games"]:
    assert m["sourceId"] not in seen
    seen.add(m["sourceId"])
    row=rows[m["sourceId"]]
    assert row["path"]==m["sourcePath"] and not row["release"].get("path")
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
