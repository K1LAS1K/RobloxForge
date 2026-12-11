"""Join an offline archive audit with the intake ledger; never approve or import a game."""
import argparse, collections, json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def load(p):return json.loads(p.read_text(encoding="utf-8"))
def queue(audit, root=ROOT):
    intake=load(root/"games/intake/index.json")
    large=load(root/"games/intake/uncopylocked-library.json")["entries"]
    if audit["revision"]!="c2399c10ce929d0dee8b881645b9943ea67b2b1c":
        raise ValueError("unexpected archive revision")
    scanned={r["path"]:r for r in audit["rows"]}
    if len(scanned)!=len(audit["rows"]) or set(scanned)!={r["path"] for r in large}:
        raise ValueError("audit and ledger paths do not match")
    counterparts={m["sourceId"] for m in load(root/intake["independentCounterpartCatalog"])["games"]}
    candidates={m["sourceId"] for m in load(root/"knowledge/games/gamerkreep-permission-candidates.json")["candidates"]}
    output=[]
    for row in large:
        a=scanned[row["path"]]
        expected=row.get("sourceSHA256") or row["release"].get("sourceSHA256")
        if expected and expected!=a.get("sha256"):raise ValueError("hash mismatch: "+row["path"])
        if row["release"].get("path"): status="source-derived"
        elif row["id"] in counterparts:status="independent-counterpart"
        elif a["status"] not in ("parsed","parsed-xml"):status="parse-quarantine"
        elif row["id"] in candidates:status="creator-permission-review"
        elif a.get("nonemptyScripts")==0 and not a.get("linkedSources"):status="scriptless-rights-review"
        elif a.get("signals") or a.get("linkedSources"):status="code-review-signals"
        else:status="code-and-rights-review"
        output.append(dict(sourceId=row["id"],path=row["path"],sha256=a.get("sha256"),status=status,
            scriptSlots=a.get("scriptSlots"),nonemptyScripts=a.get("nonemptyScripts"),signals=a.get("signals",{}),
            creatorPermissionCandidate=row["id"] in candidates,releasePath=row["release"].get("path")))
    order={"creator-permission-review":0,"scriptless-rights-review":1,"code-and-rights-review":2,"code-review-signals":3,"parse-quarantine":4,"independent-counterpart":5,"source-derived":6}
    output.sort(key=lambda r:(order[r["status"]],r["nonemptyScripts"] if r["nonemptyScripts"] is not None else 10**12,r["sourceId"]))
    return {"notice":"Prioritization only. No automatic rights, malware or runtime clearance.", "counts":dict(collections.Counter(r["status"] for r in output)),"rows":output}
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("audit",type=Path);p.add_argument("--output",type=Path,required=True);a=p.parse_args()
    data=queue(load(a.audit))
    a.output.write_text(json.dumps(data,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
    print(json.dumps(data["counts"]))
if __name__=="__main__":main()
