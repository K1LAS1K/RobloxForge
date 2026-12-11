"""Offline library catalog: enumerate actual local payloads, modules and intake records."""
import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath

ROOT=Path(__file__).resolve().parents[1]

def safe(root,relative):
    if not isinstance(relative,str) or "\\" in relative:
        raise ValueError("invalid path")
    p=PurePosixPath(relative)
    if p.is_absolute() or ".." in p.parts or not p.parts:
        raise ValueError("unsafe path: "+relative)
    path=(root/relative).resolve()
    if not path.is_relative_to(root.resolve()):
        raise ValueError("outside repository")
    if not path.is_file():
        raise ValueError("missing payload: "+relative)
    return path

def load(root,path):
    return json.loads(safe(root,path).read_text(encoding="utf-8"))

def local_path(manifest,path):
    if path.startswith("assets/") or path.startswith("games/"):
        return path
    return (PurePosixPath(manifest).parent/path).as_posix()

def build(root=ROOT,verify_hashes=False):
    root=root.resolve()
    gi=load(root,"games/index.json")
    rows=[]
    used=set()
    def add(kind,manifest,item,relative,category=None):
        p=safe(root,relative)
        if relative in used:raise ValueError("duplicate catalog path: "+relative)
        used.add(relative)
        digest=item.get("outputSHA256") or item.get("sha256")
        if verify_hashes and digest:
            with p.open("rb") as f:
                actual=hashlib.file_digest(f,"sha256").hexdigest()
            if actual!=digest:raise ValueError("hash mismatch: "+relative)
        source=item.get("sourcePath") or item.get("sourceFile") or item.get("source") or item.get("origin")
        rows.append(dict(kind=kind,id=item.get("id") or p.stem,path=relative,bytes=p.stat().st_size,manifest=manifest,category=category or item.get("kind") or item.get("type") or kind,source=source,license=item.get("license"),parts=item.get("parts",item.get("partCount")),verification=item.get("verification","See source manifest; Studio pending"),recordedSHA256=digest))
    for collection in [*gi["collections"],gi["originalExamples"]]:
        manifest=collection["catalog"]
        entries=load(root,manifest)["games"]
        if len(entries)!=collection["committedPlaceCount"]:
            raise ValueError("game collection count mismatch")
        for g in entries:
            add("game",manifest,g,local_path(manifest,g["path"]),g.get("kind") or collection.get("kind","original-example"))
    if sum(r["kind"]=="game" for r in rows)!=gi["totalCommittedPlaces"]:
        raise ValueError("game index count mismatch")
    for manifest in gi["independentAssetManifests"]:
        data=load(root,manifest)
        for a in data.get("assets",data.get("models",[])):
            add("asset",manifest,a,local_path(manifest,a["path"]))
    for module in load(root,"registry.json")["modules"]:
        add("module","registry.json",module,module["path"],module.get("category","framework"))
    intake=load(root,"games/intake/index.json")
    entries=[]
    counterparts={}
    if intake.get("independentCounterpartCatalog"):
        manifest=intake["independentCounterpartCatalog"]
        for m in load(root,manifest)["games"]:
            if m["sourceId"] in counterparts or m["path"] not in used:
                raise ValueError("duplicate or unindexed counterpart")
            counterparts[m["sourceId"]]=m
    for spec in intake["sourceCatalogs"]:
        data=load(root,spec["path"])["entries"]
        if len(data)!=spec["count"]:raise ValueError("intake count mismatch")
        for item in data:
            release=item.get("release",{})
            path=release.get("path")
            if path and path not in used:raise ValueError("unindexed intake derivative: "+path)
            counterpart=counterparts.pop(item["id"],{})
            if counterpart and (path or counterpart["sourcePath"]!=item["path"]):raise ValueError("overlapping or mismatched counterpart")
            entries.append(dict(id=item["id"],source=item["path"],archive=spec["source"],release=release,counterpart=counterpart,rights=item.get("rights")))
    if len(entries)!=intake["totalPlaceEntries"] or len({x["id"] for x in entries})!=len(entries):
        raise ValueError("intake identity/count mismatch")
    mapped=sum(bool(e["release"].get("path")) for e in entries)
    if mapped!=intake["representedSourceEntries"]:raise ValueError("intake mapped count mismatch")
    independent=sum(bool(e["counterpart"].get("path")) for e in entries)
    if counterparts or independent!=intake.get("independentCounterpartEntries",0):raise ValueError("counterpart count mismatch")
    if mapped+independent!=intake.get("sourceEntriesWithDerivativeOrCounterpart",mapped):raise ValueError("combined count mismatch")
    return rows,entries

def query(rows,term="",kind=None,category=None):
    words=term.casefold().split()
    return [r for r in rows if (kind is None or r["kind"]==kind) and (category is None or r["category"]==category)
            and all(w in json.dumps(r,ensure_ascii=False).casefold() for w in words)]

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("query",nargs="?",default="")
    p.add_argument("--kind",choices=["asset","game","module"])
    p.add_argument("--category")
    p.add_argument("--intake",action="store_true",help="Search all original source entries instead of local payloads")
    p.add_argument("--verify-hashes",action="store_true")
    p.add_argument("--limit",type=int,default=25)
    p.add_argument("--output",type=Path,help="Write complete machine-readable catalog to this path")
    a=p.parse_args()
    if not 1<=a.limit<=10000:p.error("limit must be 1–10000")
    if a.intake and (a.kind or a.category):p.error("intake does not use local kind/category filters")
    rows,intake=build(verify_hashes=a.verify_hashes)
    counts={k:sum(r["kind"]==k for r in rows) for k in ("asset","game","module")}
    result=dict(counts=counts,sourceEntries=len(intake),mappedEntries=sum(bool(e["release"].get("path")) for e in intake),independentCounterpartEntries=sum(bool(e["counterpart"].get("path")) for e in intake),combinedEntries=sum(bool(e["release"].get("path") or e["counterpart"].get("path")) for e in intake))
    if a.output:
        # The explicit output path is a local caller choice; do not download or modify any source.
        a.output.write_text(json.dumps(dict(**result,local=rows,intake=intake),indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
    if a.intake:
        words=a.query.casefold().split()
        matches=[r for r in intake if all(w in json.dumps(r,ensure_ascii=False).casefold() for w in words)]
    else:matches=query(rows,a.query,a.kind,a.category)
    print(json.dumps(dict(**result,totalMatches=len(matches),results=matches[:a.limit],notice="Local paths only; asset ID references use find_asset.py. Recorded hashes checked only with --verify-hashes. Not a runtime or rights certification."),indent=2,ensure_ascii=False))
if __name__=="__main__":main()
