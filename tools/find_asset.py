"""Find exact asset IDs or property categories in local JSON shards. Never resolves URLs."""
import argparse
from collections import Counter
import json
from pathlib import Path
import re

ROOT=Path(__file__).resolve().parents[1]
CATEGORIES={
    "audio": lambda p: p.endswith(".SoundId"),
    "animation": lambda p: p.endswith(".AnimationId"),
    "mesh": lambda p: p.lower().endswith(".meshid"),
    "image": lambda p: p.endswith((".Image",".Texture",".TextureId",".TextureID",".Graphic",".ShirtTemplate",".PantsTemplate")) or ".Skybox" in p,
    "vfx": lambda p: p.startswith(("ParticleEmitter.","Beam.","Trail.")),
    "material": lambda p: p.endswith((".ColorMap",".NormalMap",".RoughnessMap",".MetalnessMap")),
    "script-reference": lambda p: p.endswith(".Source"),
}

def search(index, exact=None, category=None, property_text=None):
    result={}
    for path in sorted(index.glob("*/assets-*.json")):
        source=path.parent.name
        for item in json.loads(path.read_text(encoding="utf-8")):
            ident=str(item["id"])
            if not re.fullmatch(r"[0-9]{1,20}",ident) or (exact is not None and exact!=ident):continue
            uses={p:n for p,n in item["uses"].items() if (category is None or CATEGORIES[category](p)) and (property_text is None or property_text.casefold() in p.casefold())}
            if not uses:continue
            record=result.setdefault(ident,{"id":ident,"uses":Counter(),"sources":[],"placeCount":0})
            record["uses"].update(uses)
            record["sources"].append({"archive":source,"examplePlace":item["examplePlace"],"placeCount":item["placeCount"]})
            record["placeCount"]+=item["placeCount"]
    return sorted(result.values(),key=lambda x:(-sum(x["uses"].values()),-x["placeCount"],int(x["id"])))

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--id")
    p.add_argument("--category",choices=sorted(CATEGORIES))
    p.add_argument("--property",dest="property_text")
    p.add_argument("--limit",type=int,default=20)
    p.add_argument("--index",type=Path,default=ROOT/"knowledge/game-index")
    a=p.parse_args()
    if not (a.id or a.category or a.property_text):p.error("provide at least one filter")
    if a.id and not re.fullmatch(r"[0-9]{1,20}",a.id):p.error("ID must be numeric")
    if not 1<=a.limit<=1000:p.error("limit must be 1–1000")
    if not a.index.is_dir():p.error("index not found")
    matches=search(a.index,a.id,a.category,a.property_text)
    print(json.dumps({"totalUniqueMatches":len(matches),"results":matches[:a.limit],"notice":"Literal historical references only, not verified asset content or rights. Occurrences and place counts can overlap across archive duplicates."},indent=2))
if __name__=="__main__":main()
