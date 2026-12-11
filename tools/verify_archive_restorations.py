"""Verify the three original-map variants without executing Roblox scripts."""
import json
from pathlib import Path
from verify_restoration import parse, compare, strings, bools, git_blob

ROOT=Path(__file__).resolve().parents[1]
IDS=("rocket-arena-restoration","haunted-mansion-restoration","timmy-killbots-restoration")
def main():
    for ident in IDS:
        folder=ROOT/"games/restored"/ident
        m=json.loads((folder/"manifest.json").read_text(encoding="utf8"))
        baseline=(ROOT/m["baselinePath"]).read_bytes()
        output=(folder/"Game.rbxl").read_bytes()
        if git_blob(baseline)!=m["baselineGitBlob"] or git_blob(output)!=m["outputGitBlob"]:
            raise ValueError("Git blob mismatch: "+ident)
        compare(baseline,output,m["changedChunks"])
        _,_,classes,props=parse(output)
        sources=strings(props["Script.Source"])
        flags=bools(props["Script.Disabled"])
        if len(sources)!=m["originalScriptSlots"] or len(flags)!=len(sources):
            raise ValueError("script count: "+ident)
        slots={s["index"]:s for s in m["enabledScripts"]}
        names=strings(props["Script.Name"])
        for i,source in enumerate(sources):
            if i in slots:
                s=slots[i]
                if names[i].decode("utf8")!=s["name"] or flags[i]!=0 or source!=(folder/s["file"]).read_bytes():
                    raise ValueError("active script mismatch: "+ident)
            elif source or flags[i]!=1:
                raise ValueError("unexpected source: "+ident)
        for cls in ("Script","LocalScript","ModuleScript","CoreScript"):
            if cls+".LinkedSource" in props and any(strings(props[cls+".LinkedSource"])):
                raise ValueError("linked source: "+ident)
            if cls!="Script" and cls+".Source" in props and any(strings(props[cls+".Source"])):
                raise ValueError("unexpected source: "+ident)
        print(ident, "verified", len(slots), "active slots; Studio pending")
if __name__=="__main__":
    main()
