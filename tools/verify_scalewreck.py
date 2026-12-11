"""Verify selected source-associated XML and exact local script embedding; never execute game code."""
import json,re
from pathlib import Path
from xml.etree import ElementTree as ET
ROOT=Path(__file__).resolve().parents[1]
catalog=json.loads((ROOT/"games/scalewreck/catalog.json").read_text())
rows={r["id"]:r for r in json.loads((ROOT/"games/intake/uncopylocked-library.json").read_text())["entries"]}
for m in catalog["games"]:
    row=rows[m["sourceId"]]
    assert row["release"]["path"]==m["path"] and row["release"]["sourceSHA256"]==m["sourceSHA256"]
    tree=ET.parse(ROOT/m["path"]).getroot()
    assert tree.tag=="roblox"
    instances=list(tree.iter("Item"))
    assert all(x.attrib["class"] in {"Workspace","Model","Part","SpawnLocation","ServerScriptService","Script"} for x in instances)
    assert sum(x.attrib["class"]=="Part" for x in instances)==m["sourcePartsRetained"]
    scripts=[x for x in instances if x.attrib["class"]=="Script"]
    assert len(scripts)==1
    source=scripts[0].find("Properties/ProtectedString[@name='Source']").text
    assert source==(ROOT/m["serverSource"]).read_text()
    assert not re.search(r"loadstring\s*\(|\brequire\s*\(|HttpService|DataStoreService|MarketplaceService|TeleportService|rbxassetid://",source)
    print(m["id"],"structure and source identity checked; Studio pending")
