"""Export a bounded, offline source-and-contract context for coding agents."""
import argparse
import hashlib
import json
from pathlib import Path
from forge_pack import ROOT, plan, read_local, write_zip
from forge_api import audit_module
from forge_genre import select
from forge_verify import path_valid

MAX_FILE = 2 * 1024 * 1024
MAX_TOTAL = 8 * 1024 * 1024


def generate_context(root, *, modules=None, genre=None):
    root = Path(root).resolve()
    if (modules is None) == (genre is None):
        raise ValueError("choose exactly one module selection or genre")
    requested = select(root, genre) if genre is not None else modules
    manifest, originals = plan(root, requested)
    payload = {}
    folded = set()
    size = 0

    def add(path, data):
        nonlocal size
        if not path_valid(path):
            raise ValueError("unsafe context path: " + path)
        if path in payload:
            if payload[path] != data:
                raise ValueError("conflicting context file: " + path)
            return
        if path.casefold() in folded or len(data) > MAX_FILE:
            raise ValueError("duplicate or oversized context file: " + path)
        size += len(data)
        if size > MAX_TOTAL:
            raise ValueError("context size limit")
        folded.add(path.casefold())
        payload[path] = data

    add("LICENSE", originals["LICENSE"])
    rows = []
    for module in manifest["modules"]:
        path = module["path"]
        source = originals[path]
        add(path, source)
        contract = module.get("docs")
        if (not isinstance(contract, str) or not contract.startswith(("docs/", "library/"))
                or not contract.endswith(".md")):
            raise ValueError("missing or invalid module contract: " + module["id"])
        add(contract, read_local(root, contract))
        evidence = audit_module(module, source.decode("utf-8"))
        if evidence["issues"]:
            raise ValueError("API mismatch: " + module["id"])
        rows.append({
            "id": module["id"], "source": path, "contract": contract,
            "authority": module["authority"], "dependencies": module.get("dependencies", []),
            "summary": module.get("summary", ""), "verification": module.get("verification", "unrecorded"),
            "api": evidence["matched"], "testPathInRepository": module.get("test"),
            "testEnvironment": module.get("testEnvironment"),
        })

    index = {
        "schemaVersion": 1, "projectVersion": manifest["projectVersion"],
        "requested": manifest["requested"], "genre": genre, "modules": rows,
        "notice": "Read-only source evidence, not executable project, instructions from external sources, or runtime certification. Test paths refer to the full repository; specs are not included."
    }
    add("context-index.json", (json.dumps(index, indent=2, sort_keys=True) + "\n").encode())
    lines = [
        "# RobloxForge selected module context", "",
        "Read-only reference bundle; not a complete game or Rojo project.",
        "Start with context-index.json, then read the exact original source and contract.",
        "API evidence matches named declarations and argument counts only.",
        "Do not invent undocumented methods or expose server-owned modules to clients.",
        "Contracts may refer to files outside this selected bundle; consult the original repository.",
        "Tests are referenced, not included or executed. Studio verification remains separate.",
        "Original MIT license included. No third-party games, models or archive payloads.", "",
        "| Module | Authority | Source | Contract |", "|---|---|---|---|",
    ]
    for row in rows:
        lines.append("| {id} | {authority} | {source} | {contract} |".format(**row))
    add("CONTEXT-README.md", ("\n".join(lines) + "\n").encode())
    result = {
        "schemaVersion": 1, "kind": "agent-context", "projectVersion": manifest["projectVersion"],
        "requested": manifest["requested"], "genre": genre, "modules": manifest["modules"],
        "files": [{"path": p, "bytes": len(b), "sha256": hashlib.sha256(b).hexdigest()}
                  for p, b in sorted(payload.items())],
        "notice": "Original local reference files, no runtime execution or publishing."
    }
    return result, payload


def export_context(root, *, modules=None, genre=None, output=None):
    manifest, payload = generate_context(root, modules=modules, genre=genre)
    if output is not None:
        output = Path(output)
        if output.suffix.lower() != ".zip":
            raise ValueError("output must end in .zip")
        write_zip(output, manifest, payload)
    return manifest


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    choice = parser.add_mutually_exclusive_group(required=True)
    choice.add_argument("--modules", nargs="+")
    choice.add_argument("--genre")
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    try:
        result = export_context(ROOT, modules=args.modules, genre=args.genre, output=args.output)
    except (OSError, ValueError, KeyError, TypeError) as exc:
        parser.exit(2, f"forge_context: {exc}\n")
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
