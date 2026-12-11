"""Offline, machine-readable module discovery for humans and coding agents."""
import argparse
import json
import re
from pathlib import Path
from forge_pack import ROOT, ID, read_local, plan
from forge_genre import load_presets

TOKEN = re.compile(r"[a-z0-9]+")
AUTHORITIES = ("server", "client", "shared")


def tokens(value):
    return TOKEN.findall(value.casefold())


def catalog(root):
    root = Path(root).resolve()
    reg = json.loads(read_local(root, "registry.json"))
    ids = [m["id"] for m in reg["modules"]]
    # Validate the whole dependency graph and all actual original payload paths.
    manifest, payload = plan(root, ids)
    presets = load_presets(root)
    by_id = {m["id"]: m for m in manifest["modules"]}
    genres = {mid: [] for mid in ids}
    for pid, preset in sorted(presets.items()):
        closure, _ = plan(root, preset["modules"])
        for m in closure["modules"]:
            genres[m["id"]].append(pid)
    hashes = {f["path"]: f for f in manifest["files"]}
    rows = []
    for mid in sorted(by_id):
        m = by_id[mid]
        path = m["path"]
        test = m.get("test")
        if test:
            # Check existence and source locality, never execute a test here.
            read_local(root, test, module=True)
            if not test.endswith(".spec.luau") or Path(test).parent != Path(path).parent:
                raise ValueError("invalid spec path: " + test)
        doc = m.get("docs")
        if doc:
            read_local(root, doc)
            if not doc.endswith(".md") or not doc.startswith(("docs/", "library/")):
                raise ValueError("invalid contract path: " + doc)
        closure, _ = plan(root, [mid])
        rows.append({
            "id": mid, "path": path, "category": m.get("category", "framework"),
            "authority": m["authority"], "status": m["status"],
            "verification": m.get("verification", "unrecorded"),
            "api": m.get("api", []), "summary": m.get("summary", ""),
            "docs": doc, "test": test, "testEnvironment": m.get("testEnvironment"),
            "dependencies": m.get("dependencies", []),
            "dependencyClosure": [d["id"] for d in closure["modules"] if d["id"] != mid],
            "genres": genres[mid], "bytes": len(payload[path]), "sha256": hashes[path]["sha256"],
        })
    return {"projectVersion": reg.get("projectVersion"), "moduleCount": len(rows),
            "presetCount": len(presets), "modules": rows,
            "notice": "Verified local paths and declared dependency graph; no execution or Studio certification."}


def search(rows, query="", authority=None, category=None, genre=None):
    terms = tokens(query)
    hits = []
    for row in rows:
        if authority and row["authority"] != authority:
            continue
        if category and row["category"] != category:
            continue
        if genre and genre not in row["genres"]:
            continue
        ident = " ".join(tokens(row["id"]))
        primary = set(tokens(row["id"] + " " + row["category"]))
        secondary = set(tokens(row["summary"] + " " + " ".join(row["api"])))
        tertiary = set(tokens(row["path"] + " " + " ".join(row["genres"])))
        if not all(t in primary or t in secondary or t in tertiary for t in terms):
            continue
        score = sum(8 if t in primary else 4 if t in secondary else 1 for t in terms)
        if terms and " ".join(terms) == ident:
            score += 100
        hits.append((score, row))
    return [dict(row, score=score) for score, row in sorted(hits, key=lambda x: (-x[0], x[1]["id"]))]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("query", nargs="?", default="")
    parser.add_argument("--authority", choices=AUTHORITIES)
    parser.add_argument("--category")
    parser.add_argument("--genre")
    parser.add_argument("--limit", type=int, default=20)
    args = parser.parse_args()
    if not 1 <= args.limit <= 1000:
        parser.error("limit must be 1–1000")
    try:
        info = catalog(ROOT)
        if args.genre and args.genre not in load_presets(ROOT):
            raise ValueError("unknown genre: " + args.genre)
        hits = search(info.pop("modules"), args.query, args.authority, args.category, args.genre)
        info.update(totalMatches=len(hits), results=hits[:args.limit])
    except (OSError, ValueError, KeyError, TypeError) as exc:
        parser.exit(2, f"forge_discover: {exc}\n")
    print(json.dumps(info, indent=2))


if __name__ == "__main__":
    main()
