"""Rank local audit records for human/AI review. No downloading, execution or publication."""
import argparse
from collections import defaultdict
import json
from pathlib import Path
import re
from library_catalog import ROOT, load

ARCHIVES={
 "Biggest_Uncopylocked_Roblox_Games_Library-main.zip":("uncopylocked-library","Biggest_Uncopylocked_Roblox_Games_Library-main/"),
 "Old-Open-Source-Levels-master.zip":("old-levels","Old-Open-Source-Levels-master/"),
 "Coding-Roblox-Games-Made-Easy-main.zip":("packt-examples","Coding-Roblox-Games-Made-Easy-main/"),
 "RobloxGames-main.zip":("roblox-games","RobloxGames-main/"),
 "roblox-additive-game-main.zip":("additive-game","roblox-additive-game-main/")
}
def key(row):
    source,prefix=ARCHIVES[row["archive"]]
    path=row["path"]
    if not path.startswith(prefix):raise ValueError("unexpected archive prefix")
    return source,path[len(prefix):].replace("!/","/")
def merge(audit, intake):
    if audit.get("errors"):raise ValueError("incomplete source audit")
    index={}
    for item in intake:
        k=(item["archive"],item["path"])
        if k in index:raise ValueError("duplicate intake key")
        index[k]=item
    groups=defaultdict(list)
    seen=set()
    for row in audit["rows"]:
        k=key(row)
        if k in seen or k not in index:raise ValueError("unmatched or duplicate source "+str(k))
        seen.add(k)
        item=index[k]
        sha=row["sha256"]
        if not isinstance(sha,str) or not re.fullmatch("[a-f0-9]{64}",sha):raise ValueError("invalid source digest")
        release=item.get("release",{})
        expected=item.get("sourceSHA256") or release.get("sourceSHA256")
        if expected and expected!=sha:raise ValueError("source hash mismatch "+str(k))
        counts=[row.get(x) for x in ("script_slots","readable_slots","nonempty_scripts","linked_sources")]
        if any(type(v) is not int or v<0 for v in counts):raise ValueError("invalid counts")
        slot,readable,nonempty,links=counts
        if nonempty>readable or readable>slot:raise ValueError("inconsistent script counts")
        groups[sha].append(dict(id=item["id"],archive=k[0],path=k[1],rights=item.get("rights"),
          release=release,scriptSlots=slot,readableSlots=readable,nonemptyScripts=nonempty,linkedSources=links,
          classes=row.get("classes",{}),signals=row.get("signals",{}),instances=row.get("instances"),
          normalizedXML=row.get("xml_inventory_normalized",False)))
    if set(index)!=seen:raise ValueError("audit does not cover all intake entries")
    result=[]
    for sha,aliases in groups.items():
        aliases.sort(key=lambda a:(not bool(a["release"].get("path")),a["archive"],a["path"]))
        a=aliases[0]
        mapped=any(x["release"].get("path") for x in aliases)
        unreadable=any(x["scriptSlots"]!=x["readableSlots"] for x in aliases)
        no_code=all(x["scriptSlots"]==0 and x["linkedSources"]==0 for x in aliases)
        tier="mapped" if mapped else "manual-parser-review" if unreadable else "rights-first-scriptless" if no_code else "rights-and-code-review"
        result.append(dict(sha256=sha,tier=tier,aliasCount=len(aliases),aliases=aliases,
                           reviewWork=max(x["scriptSlots"]+x["linkedSources"] for x in aliases),
                           publicationAuthorized=False))
    order={"rights-first-scriptless":0,"rights-and-code-review":1,"manual-parser-review":2,"mapped":3}
    return sorted(result,key=lambda g:(order[g["tier"]],g["reviewWork"],g["sha256"]))
def read_intake(root):
    index=load(root,"games/intake/index.json")
    entries=[]
    for spec in index["sourceCatalogs"]:
        items=load(root,spec["path"])["entries"]
        if len(items)!=spec["count"]:raise ValueError("intake count mismatch")
        entries.extend(dict(x,archive=spec["source"]) for x in items)
    return entries
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("audit",type=Path)
    p.add_argument("--output",type=Path)
    p.add_argument("--tier",choices=["mapped","manual-parser-review","rights-first-scriptless","rights-and-code-review"])
    p.add_argument("--limit",type=int,default=20)
    a=p.parse_args()
    if not 1<=a.limit<=1000:p.error("limit must be 1-1000")
    groups=merge(json.loads(a.audit.read_text(encoding="utf8")),read_intake(ROOT))
    counts={t:sum(g["tier"]==t for g in groups) for t in ("mapped","manual-parser-review","rights-first-scriptless","rights-and-code-review")}
    report=dict(uniqueFiles=len(groups),sourceEntries=sum(g["aliasCount"] for g in groups),tiers=counts,
        notice="Review order only. Never infer permission, safety or runtime compatibility from counts or absence of flags.",
        groups=groups)
    if a.output:
        with a.output.open("x",encoding="utf8") as f:json.dump(report,f,ensure_ascii=False,indent=2)
    print(json.dumps(dict(**{k:v for k,v in report.items() if k!="groups"},groups=[g for g in groups if not a.tier or g["tier"]==a.tier][:a.limit]),ensure_ascii=False,indent=2))
if __name__=="__main__":main()
