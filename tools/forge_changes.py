"""Offline snapshots and conservative change-impact reports for registered modules."""
import argparse
import hashlib
import json
from pathlib import Path
from forge_pack import ROOT, ID, read_local
from forge_discover import catalog
from forge_verify import HASH, unique_object

MAX_SNAPSHOT = 4 * 1024 * 1024
FIELDS = ("path", "authority", "category", "status", "verification", "api",
          "dependencies", "genres", "sha256", "docs", "docsSha256", "test",
          "testSha256", "testEnvironment", "summary")


def snapshot(root):
    root = Path(root).resolve()
    info = catalog(root)
    hashes = {}
    def digest(path):
        if path is None:
            return None
        if path not in hashes:
            hashes[path] = hashlib.sha256(read_local(root, path)).hexdigest()
        return hashes[path]
    rows = []
    for source in info["modules"]:
        row = dict(source, docsSha256=digest(source["docs"]),
                   testSha256=digest(source["test"]))
        rows.append({"id": row["id"], **{key: row[key] for key in FIELDS}})
    result = {"schemaVersion": 1, "projectVersion": info["projectVersion"], "modules": rows}
    validate(result)
    return result


def validate(data):
    if (not isinstance(data, dict) or type(data.get("schemaVersion")) is not int
            or data["schemaVersion"] != 1 or not isinstance(data.get("projectVersion"), str)
            or not isinstance(data.get("modules"), list) or len(data["modules"]) > 1000):
        raise ValueError("invalid snapshot schema")
    rows = {}
    for row in data["modules"]:
        if not isinstance(row, dict) or set(row) != {"id", *FIELDS}:
            raise ValueError("invalid snapshot row")
        mid = row["id"]
        if not isinstance(mid, str) or not ID.fullmatch(mid) or mid in rows:
            raise ValueError("invalid/duplicate module ID")
        for key in ("path", "category", "status", "verification", "summary"):
            if not isinstance(row[key], str):
                raise ValueError("invalid text field: " + key)
        if row["authority"] not in ("server", "client", "shared"):
            raise ValueError("invalid authority")
        for key in ("api", "dependencies", "genres"):
            values = row[key]
            if (not isinstance(values, list) or len(values) > 1000
                    or any(not isinstance(v, str) for v in values)
                    or len(values) != len(set(values))):
                raise ValueError("invalid list field: " + key)
        if not isinstance(row["sha256"], str) or not HASH.fullmatch(row["sha256"]):
            raise ValueError("invalid source hash")
        for path, digest in (("docs", "docsSha256"), ("test", "testSha256")):
            if row[path] is None:
                if row[digest] is not None:
                    raise ValueError("hash without path")
            elif (not isinstance(row[path], str) or not isinstance(row[digest], str)
                  or not HASH.fullmatch(row[digest])):
                raise ValueError("invalid auxiliary hash")
        if row["testEnvironment"] not in (None, "luau-cli", "roblox-engine"):
            raise ValueError("invalid test environment")
        rows[mid] = row
    for mid, row in rows.items():
        for dep in row["dependencies"]:
            if dep not in rows or dep == mid:
                raise ValueError("unknown or self dependency: " + mid)
    # Validate DAG without recursive traversal of untrusted snapshot data.
    unresolved = {mid: set(row["dependencies"]) for mid, row in rows.items()}
    while unresolved:
        leaves = {mid for mid, deps in unresolved.items() if not deps}
        if not leaves:
            raise ValueError("dependency cycle")
        unresolved = {mid: deps - leaves for mid, deps in unresolved.items() if mid not in leaves}
    return rows


def read_snapshot(path):
    with Path(path).open("rb") as stream:
        raw = stream.read(MAX_SNAPSHOT + 1)
    if len(raw) > MAX_SNAPSHOT:
        raise ValueError("snapshot size limit")
    data = json.loads(raw, object_pairs_hook=unique_object)
    validate(data)
    return data


def write_snapshot(path, data):
    validate(data)
    raw = (json.dumps(data, indent=2, sort_keys=True) + "\n").encode("utf-8")
    if len(raw) > MAX_SNAPSHOT:
        raise ValueError("snapshot size limit")
    with Path(path).open("xb") as stream:
        stream.write(raw)


def compare(before, after):
    old, new = validate(before), validate(after)
    added, removed = sorted(new.keys() - old.keys()), sorted(old.keys() - new.keys())
    changed = []
    for mid in sorted(old.keys() & new.keys()):
        a, b = old[mid], new[mid]
        fields = [key for key in FIELDS if a[key] != b[key]]
        if not fields:
            continue
        removed_api = sorted(set(a["api"]) - set(b["api"]))
        added_api = sorted(set(b["api"]) - set(a["api"]))
        risk = []
        if removed_api:
            risk.append("declared API removed or edited")
        if a["authority"] != b["authority"]:
            risk.append("authority changed")
        if a["path"] != b["path"]:
            risk.append("source path changed")
        if set(a["dependencies"]) != set(b["dependencies"]):
            risk.append("dependency selection changed")
        if a["status"] != b["status"]:
            risk.append("implementation status changed")
        changed.append({"id": mid, "fields": fields, "removedApi": removed_api,
                        "addedApi": added_api, "reviewFlags": risk})
    seeds = set(added + removed + [row["id"] for row in changed])
    reverse = {}
    for rows in (old, new):
        for mid, row in rows.items():
            for dep in row["dependencies"]:
                reverse.setdefault(dep, set()).add(mid)
    affected = set(seeds)
    pending = list(seeds)
    while pending:
        for consumer in reverse.get(pending.pop(), ()):
            if consumer not in affected:
                affected.add(consumer)
                pending.append(consumer)
    genres = sorted({genre for rows in (old, new) for mid in affected if mid in rows
                     for genre in rows[mid]["genres"]})
    return {"beforeVersion": before["projectVersion"], "afterVersion": after["projectVersion"],
            "added": added, "removed": removed, "changed": changed,
            "indirectlyAffected": sorted(affected - seeds),
            "affectedGenres": genres, "reviewRequired": bool(removed or any(r["reviewFlags"] for r in changed)),
            "notice": "Conservative metadata/hash and declared dependency comparison. No behavioral compatibility, migration, runtime or signature guarantee."}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    snap = sub.add_parser("snapshot")
    snap.add_argument("--output", type=Path)
    diff = sub.add_parser("diff")
    diff.add_argument("before", type=Path)
    diff.add_argument("after", type=Path, nargs="?")
    diff.add_argument("--check", action="store_true")
    args = parser.parse_args()
    try:
        if args.command == "snapshot":
            result = snapshot(ROOT)
            if args.output:
                write_snapshot(args.output, result)
        else:
            result = compare(read_snapshot(args.before),
                             read_snapshot(args.after) if args.after else snapshot(ROOT))
    except (OSError, ValueError, KeyError, TypeError, RecursionError) as exc:
        parser.exit(2, f"forge_changes: {exc}\n")
    print(json.dumps(result, indent=2))
    if args.command == "diff" and args.check and result["reviewRequired"]:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
