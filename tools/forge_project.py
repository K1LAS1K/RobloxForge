"""Generate a standalone, authority-separated Rojo starter ZIP from original modules."""
import argparse
import hashlib
import json
import re
from pathlib import Path, PurePosixPath
from forge_pack import ROOT, plan, write_zip

SERVICES = {"server": "ServerScriptService", "shared": "ReplicatedStorage",
            "client": "StarterPlayer.StarterPlayerScripts"}
NAME = re.compile(r"[A-Za-z][A-Za-z0-9_-]{0,63}\Z")


def generate(root, requested, name="ForgeStarter"):
    if not isinstance(name, str) or not NAME.fullmatch(name):
        raise ValueError("invalid project name")
    source, original = plan(root, requested)
    tree = {
        "$className": "DataModel",
        "ServerScriptService": {"$className": "ServerScriptService"},
        "ReplicatedStorage": {"$className": "ReplicatedStorage"},
        "StarterPlayer": {"$className": "StarterPlayer", "StarterPlayerScripts": {
            "$className": "StarterPlayerScripts"}},
        "Workspace": {"$className": "Workspace",
                      "Baseplate": {"$className": "Part", "$properties": {
                          "Anchored": True, "Size": [128, 2, 128], "Position": [0, -1, 0]}},
                      "SpawnLocation": {"$className": "SpawnLocation", "$properties": {
                          "Anchored": True, "Position": [0, 1, 0]}}}
    }
    payload = {"LICENSE": original["LICENSE"]}
    installed = []
    for module in source["modules"]:
        authority = module["authority"]
        path = module["path"]
        parts = PurePosixPath(path).parts
        # Preserve source hierarchy inside each authority root, including case.
        leaf = PurePosixPath(path).stem
        if "." in leaf or leaf.startswith("$"):
            raise ValueError("unsupported module name: " + path)
        destination = f"modules/{authority}/{path}"
        payload[destination] = original[path]
        service = SERVICES[authority]
        node = tree
        for segment in service.split("."):
            node = node[segment]
        folders = ("ForgeModules", *parts[:-1])
        for folder in folders:
            node = node.setdefault(folder, {"$className": "Folder"})
            if "$path" in node:
                raise ValueError("module/folder collision: " + path)
        if leaf in node:
            raise ValueError("module/folder collision: " + path)
        node[leaf] = {"$path": destination}
        installed.append({"id": module["id"], "authority": authority,
                          "instance": ".".join((service, *folders, leaf)),
                          "source": path, "path": destination,
                          "dependencies": module.get("dependencies", [])})
    project = {"name": name, "tree": tree}
    payload["default.project.json"] = (json.dumps(project, indent=2) + "\n").encode()
    lines = [
        "# " + name, "", "Generated original-module starter. No third-party scripts or assets.",
        "", "1. Extract this ZIP into a new folder.",
        "2. Install Rojo and run `rojo build default.project.json -o Game.rbxlx`.",
        "3. Open Game.rbxlx in Roblox Studio. The map has a baseplate and spawn.",
        "4. Add your game scripts, select modules below, and test server/client behavior.",
        "", "Modules are not automatically required; no gameplay is installed.",
        "Use the original registry/API contracts for constructor injection and validation.",
        "Keep server modules private; do not move them to ReplicatedStorage.",
        "", "## Installed modules", "",
    ]
    for m in installed:
        lines.append(f"- {m['id']} — {m['instance']} ({m['authority']})")
    payload["README.md"] = ("\n".join(lines) + "\n").encode()
    manifest = {"schemaVersion": 1, "projectVersion": source["projectVersion"],
                "requested": source["requested"], "modules": installed,
                "files": [{"path": p, "bytes": len(b), "sha256": hashlib.sha256(b).hexdigest()}
                          for p, b in sorted(payload.items())],
                "notice": "Generated source starter; Rojo build and Studio playtest are separate verification steps."}
    return manifest, payload


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("modules", nargs="+")
    parser.add_argument("--name", default="ForgeStarter")
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    try:
        manifest, payload = generate(ROOT, args.modules, args.name)
        write_zip(args.output, manifest, payload)
    except (OSError, ValueError, KeyError, TypeError) as exc:
        parser.exit(2, f"forge_project: {exc}\n")
    print(json.dumps(manifest, indent=2))


if __name__ == "__main__":
    main()
