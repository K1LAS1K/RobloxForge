"""One entry point for module discovery, genre/example exports and verification."""
import argparse
import json
import shutil
from pathlib import Path
from forge_pack import ROOT, plan, write_zip
from forge_discover import catalog, search
from forge_genre import load_presets, select
from forge_project import generate
from forge_example import EXAMPLES, generate_example
from forge_verify import verify
from forge_doctor import inspect
from forge_place import build_place
from forge_api import audit
from forge_context import export_context
from forge_changes import snapshot, write_snapshot, read_snapshot, compare
import subprocess
import xml.etree.ElementTree as ET


def overview(root):
    info = catalog(root)
    return {"projectVersion": info["projectVersion"], "moduleCount": info["moduleCount"],
            "genres": [{"id": k, "description": v["description"]}
                       for k, v in sorted(load_presets(root).items())],
            "examples": sorted(EXAMPLES),
            "rojoOnPath": shutil.which("rojo") is not None,
            "notice": "Source ZIPs only; no automatic publishing, installation or Studio verification."}


def export(root, *, genre=None, example=None, modules=None, extras=(), name=None, output=None):
    if sum((genre is not None, example is not None, modules is not None)) != 1:
        raise ValueError("choose exactly one genre, example or module selection")
    if example is not None:
        if extras or name is not None:
            raise ValueError("authored examples do not support --add or --name")
        manifest, payload = generate_example(root, example)
    else:
        ids = select(root, genre, extras) if genre is not None else sorted(set(modules) | set(extras))
        manifest, payload = generate(root, ids, name or "ForgeStarter")
    if output is not None:
        output = Path(output)
        if output.suffix.lower() != ".zip":
            raise ValueError("output must end in .zip")
        write_zip(output, manifest, payload)
    return manifest


def wizard(root, read=input, say=print):
    """Interactive, local-only selector; blank/q cancels without a write."""
    presets = sorted(load_presets(root))
    examples = sorted(EXAMPLES)
    choices = [("example", x) for x in examples] + [("genre", x) for x in presets]
    say("RobloxForge | Original example or genre module starter")
    for i, (kind, key) in enumerate(choices, 1):
        say(f"{i:2}. {key} ({kind})")
    selected = read("Choose a number (q to cancel): ").strip()
    if selected.lower() in ("", "q"):
        return None
    try:
        number = int(selected)
    except ValueError:
        raise ValueError("enter a listed number") from None
    if not 1 <= number <= len(choices):
        raise ValueError("enter a listed number")
    kind, key = choices[number-1]
    say("Examples contain existing game scripts; genres contain modules only.")
    default = Path.cwd() / (key + ".zip")
    raw = read(f"Output ZIP [{default}] (q to cancel): ").strip()
    if raw.lower() == "q":
        return None
    output = Path(raw).expanduser() if raw else default
    manifest = export(root, **{kind: key}, output=output)
    say(f"Created: {output.resolve()}")
    say("Extract into an empty folder; run rojo build default.project.json -o Game.rbxlx.")
    say("Open Game.rbxlx in Studio and test. No live publish was performed.")
    return manifest


def parser():
    p = argparse.ArgumentParser(description=__doc__)
    sub = p.add_subparsers(dest="command")
    sub.add_parser("list", help="List genres, examples and local Rojo availability")
    find = sub.add_parser("search", help="Search registered module metadata")
    find.add_argument("query", nargs="?", default="")
    find.add_argument("--authority", choices=["server", "client", "shared"])
    find.add_argument("--category")
    find.add_argument("--genre")
    find.add_argument("--limit", type=int, default=20)
    for cmd in ("plan", "build"):
        b = sub.add_parser(cmd, help="Inspect or export a standalone source project")
        choice = b.add_mutually_exclusive_group(required=True)
        choice.add_argument("--genre")
        choice.add_argument("--example")
        choice.add_argument("--modules", nargs="+")
        b.add_argument("--add", action="append", default=[])
        b.add_argument("--name")
        if cmd == "build":
            b.add_argument("--output", required=True, type=Path)
    v = sub.add_parser("verify", help="Check a source ZIP's internal integrity")
    v.add_argument("archive", type=Path)
    d = sub.add_parser("doctor", help="Inspect pristine generated module starter")
    d.add_argument("directory", type=Path)
    place = sub.add_parser("place", help="Build an original example with installed Rojo")
    place.add_argument("--example", choices=sorted(EXAMPLES), required=True)
    place.add_argument("--output", type=Path, required=True)
    place.add_argument("--rojo", type=Path)
    api = sub.add_parser("api", help="Compare registered API names and arity to source declarations")
    api.add_argument("modules", nargs="*")
    api.add_argument("--check", action="store_true")
    ctx = sub.add_parser("context", help="Export selected original source and contract references")
    choice = ctx.add_mutually_exclusive_group(required=True)
    choice.add_argument("--modules", nargs="+")
    choice.add_argument("--genre")
    ctx.add_argument("--output", type=Path)
    snap = sub.add_parser("snapshot", help="Record registered module metadata and hashes")
    snap.add_argument("--output", type=Path)
    diff = sub.add_parser("diff", help="Compare module snapshots and declared dependency impact")
    diff.add_argument("before", type=Path)
    diff.add_argument("after", type=Path, nargs="?")
    diff.add_argument("--check", action="store_true")
    sub.add_parser("wizard", help="Interactively export a source project")
    return p


def main(argv=None, root=ROOT):
    p = parser()
    a = p.parse_args(argv)
    if a.command is None:
        p.print_help()
        return 0
    try:
        if a.command == "list":
            result = overview(root)
        elif a.command == "search":
            if not 1 <= a.limit <= 1000:
                raise ValueError("limit must be 1–1000")
            if a.genre and a.genre not in load_presets(root):
                raise ValueError("unknown genre: " + a.genre)
            info = catalog(root)
            rows = search(info.pop("modules"), a.query, a.authority, a.category, a.genre)
            result = dict(info, totalMatches=len(rows), results=rows[:a.limit])
        elif a.command in ("plan", "build"):
            result = export(root, genre=a.genre, example=a.example, modules=a.modules,
                            extras=a.add, name=a.name, output=getattr(a, "output", None))
        elif a.command == "snapshot":
            result = snapshot(root)
            if a.output:
                write_snapshot(a.output, result)
        elif a.command == "diff":
            result = compare(read_snapshot(a.before), read_snapshot(a.after) if a.after else snapshot(root))
            if a.check and result["reviewRequired"]:
                print(json.dumps(result, indent=2))
                return 1
        elif a.command == "context":
            result = export_context(root, modules=a.modules, genre=a.genre, output=a.output)
        elif a.command == "api":
            result = audit(root, a.modules)
            if a.check and result["issueCount"]:
                print(json.dumps(result, indent=2))
                return 1
        elif a.command == "place":
            result = build_place(root, a.example, a.output, a.rojo)
        elif a.command == "verify":
            result = verify(a.archive)
        elif a.command == "doctor":
            result = inspect(a.directory, root)
        else:
            wizard(root)
            return 0
    except (EOFError, KeyboardInterrupt):
        print("\nCancelled.")
        return 130
    except (OSError, ValueError, KeyError, TypeError, RuntimeError, RecursionError, subprocess.SubprocessError, ET.ParseError, __import__("zipfile").BadZipFile) as exc:
        p.exit(2, f"forge: {exc}\n")
    print(json.dumps(result, indent=2))
    return 0
