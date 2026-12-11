"""List, inspect or generate curated genre starters without network access."""
import argparse
import json
from pathlib import Path
from forge_pack import ROOT, ID, read_local, plan, write_zip
from forge_project import generate


def load_presets(root):
    root = Path(root).resolve()
    data = json.loads(read_local(root, "templates/genre-presets.json"))
    if data.get("schemaVersion") != 1:
        raise ValueError("unsupported preset schema")
    result = {}
    for preset in data["presets"]:
        pid, modules = preset["id"], preset["modules"]
        if not isinstance(pid, str) or not ID.fullmatch(pid) or pid in result:
            raise ValueError("invalid or duplicate preset id")
        if (not isinstance(modules, list) or not modules
                or any(not isinstance(mid, str) or not ID.fullmatch(mid) for mid in modules)
                or len(set(modules)) != len(modules)):
            raise ValueError("invalid or duplicate module selection: " + pid)
        if not isinstance(preset["description"], str) or not preset["description"].strip():
            raise ValueError("missing description: " + pid)
        result[pid] = preset
    return result


def select(root, genre, extras=()):
    presets = load_presets(root)
    if genre not in presets:
        raise ValueError("unknown genre: " + genre)
    return sorted(set(presets[genre]["modules"]) | set(extras))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("list", help="List curated genre selections")
    for command in ("plan", "build"):
        p = sub.add_parser(command)
        p.add_argument("genre")
        p.add_argument("--add", action="append", default=[], metavar="MODULE_ID")
        if command == "build":
            p.add_argument("--name", default="ForgeStarter")
            p.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    try:
        if args.command == "list":
            result = list(load_presets(ROOT).values())
        else:
            requested = select(ROOT, args.genre, args.add)
            if args.command == "plan":
                result, _ = plan(ROOT, requested)
            else:
                result, payload = generate(ROOT, requested, args.name)
                write_zip(args.output, result, payload)
    except (OSError, ValueError, KeyError, TypeError) as exc:
        parser.exit(2, f"forge_genre: {exc}\n")
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
