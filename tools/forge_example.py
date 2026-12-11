"""Export allowlisted original example projects as standalone source ZIPs."""
import argparse
import hashlib
import json
import posixpath
from pathlib import Path, PurePosixPath
from forge_pack import ROOT, plan, read_local, write_zip
from forge_verify import path_valid, unique_object

# Explicit source allowlists. No arbitrary third-party projects, directories,
# scripts or models can be pulled in through a new Rojo path.
EXAMPLES = {
    "framework-starter": {
        "modules": ("inventory", "progression", "rate-limiter"),
        "extra": {"src/server/SmokeTest.server.luau": "server"},
    },
    "grid-world": {
        "modules": ("grid-plan",),
        "extra": {
            "templates/grid-world/World.server.luau": "server",
            **{f"assets/models/grid-world/{name}.rbxmx": "asset"
               for name in ("grass", "forest", "tower")},
        },
    },
    "crystal-expedition": {
        "modules": ("resource-ledger", "objective-set", "cooldowns", "resource-node", "expedition-state"),
        "extra": {"templates/crystal-expedition/Expedition.server.luau": "server",
                  "templates/crystal-expedition/ExpeditionHUD.client.luau": "client"},
    },
    "guard-escape": {
        "modules": ("grid-path", "waypoint-cursor", "npc-decision"),
        "extra": {"templates/guard-escape/GuardEscape.server.luau": "server",
                  "templates/guard-escape/GuardHUD.client.luau": "client"},
    },
    "trade-plaza": {
        "modules": ("trade-invites", "remote-budget", "trade-protocol"),
        "extra": {"templates/trade-plaza/TradePlaza.server.luau": "server",
                  "templates/trade-plaza/TradeHUD.client.luau": "client"},
    },
    "checkpoint-rally": {
        "modules": ("race-progress", "scoreboard", "player-stats", "race-motion", "race-gate-timing"),
        "extra": {"templates/checkpoint-rally/Rally.server.luau": "server",
                  "templates/checkpoint-rally/RallyHUD.client.luau": "client"},
    },
    "crystal-defense": {
        "modules": ("wave-plan", "wave-director", "tower-target", "vitality", "resource-ledger", "cooldowns", "tower-upgrade", "enemy-profile", "splash-targets"),
        "extra": {"templates/crystal-defense/Defense.server.luau": "server",
                  "templates/crystal-defense/DefenseHUD.client.luau": "client"},
    },
    "harvest-valley": {
        "modules": ("farm-session", "quest-chain"),
        "extra": {"templates/harvest-valley/Harvest.server.luau": "server",
                  "templates/harvest-valley/HarvestHUD.client.luau": "client"},
    },
    "control-arena": {
        "modules": ("capture-point", "team-roster", "team-score"),
        "extra": {"templates/control-arena/Arena.server.luau": "server",
                  "templates/control-arena/ArenaHUD.client.luau": "client"},
    },
}
SERVICES = {"server": ("ServerScriptService", "ServerStorage"),
            "client": ("StarterPlayer",), "shared": ("ReplicatedStorage",),
            "asset": ("ServerStorage",)}
MAX_SOURCE_BYTES = 2 * 1024 * 1024


def generate_example(root, example):
    root = Path(root).resolve()
    if example not in EXAMPLES:
        raise ValueError("unknown example: " + str(example))
    config = EXAMPLES[example]
    source, originals = plan(root, config["modules"])
    allowed = dict(config["extra"])
    allowed.update({m["path"]: m["authority"] for m in source["modules"]})
    prefix = "templates/" + example
    project = json.loads(read_local(root, prefix + "/default.project.json"),
                         object_pairs_hook=unique_object)
    if not isinstance(project, dict) or not isinstance(project.get("name"), str):
        raise ValueError("invalid project")
    if set(project) != {"name", "tree"} or not isinstance(project["tree"], dict):
        raise ValueError("unsupported project schema")
    if project["tree"].get("$className") != "DataModel":
        raise ValueError("invalid project root")
    payload = {"LICENSE": originals["LICENSE"]}
    used = set()
    installed = []

    def walk(node, location):
        if not isinstance(node, dict):
            raise ValueError("invalid Rojo node")
        if set(k for k in node if k.startswith("$")) - {"$className", "$properties", "$path"}:
            raise ValueError("unsupported Rojo directive")
        if "$path" in node:
            raw = node["$path"]
            if (not isinstance(raw, str) or "\\" in raw or raw.startswith("/")
                    or not location or set(node) != {"$path"}):
                raise ValueError("invalid project source reference")
            # Normalize trusted relative references, then enforce the exact
            # allowlist and read_local's symlink/containment checks.
            path = posixpath.normpath(prefix + "/" + raw)
            if raw != posixpath.relpath(path, prefix):
                raise ValueError("noncanonical project source: " + raw)
            if path not in allowed or path in used:
                raise ValueError("unapproved or duplicate project source: " + path)
            authority = allowed[path]
            if location[0] not in SERVICES[authority]:
                raise ValueError("authority boundary: " + path)
            if authority == "client" and tuple(location[:2]) != ("StarterPlayer", "StarterPlayerScripts"):
                raise ValueError("client location: " + path)
            data = originals.get(path)
            if data is None:
                data = read_local(root, path)
            if len(data) > MAX_SOURCE_BYTES:
                raise ValueError("source too large: " + path)
            destination = "sources/" + path
            if not path_valid(destination):
                raise ValueError("unsafe output path")
            payload[destination] = data
            used.add(path)
            node["$path"] = destination
            installed.append({"source": path, "path": destination,
                              "instance": ".".join(location), "authority": authority})
        else:
            for key, child in node.items():
                if not key.startswith("$"):
                    if not path_valid(key) or "/" in key or "." in key:
                        raise ValueError("invalid instance name")
                    walk(child, (*location, key))

    walk(project["tree"], ())
    if used != set(allowed):
        raise ValueError("missing allowlisted sources: " + repr(sorted(set(allowed)-used)))
    payload["default.project.json"] = (json.dumps(project, indent=2) + "\n").encode()
    payload["ORIGINAL-README.md"] = read_local(root, prefix + "/README.md")
    payload["README.md"] = (
        "# " + project["name"] + "\n\n"
        "Standalone RobloxForge original example source export.\n\n"
        "1. Extract into a new empty directory.\n"
        "2. Run `rojo build default.project.json -o Game.rbxlx` there.\n"
        "3. Open Game.rbxlx in Roblox Studio and test locally.\n\n"
        "ORIGINAL-README.md documents the gameplay and limitations; its repository-relative build command is replaced by step 2 above.\n"
        "No publishing, runtime verification or live persistence is implied.\n"
    ).encode()
    manifest = {"schemaVersion": 1, "projectVersion": source["projectVersion"],
                "kind": "original-example", "example": example,
                "requested": source["requested"], "modules": source["modules"],
                "installed": sorted(installed, key=lambda x: x["instance"]),
                "files": [{"path": p, "bytes": len(b), "sha256": hashlib.sha256(b).hexdigest()}
                          for p, b in sorted(payload.items())],
                "notice": "Standalone original source example; Rojo and Studio verification remain separate."}
    return manifest, payload


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("list")
    for cmd in ("plan", "build"):
        p = sub.add_parser(cmd)
        p.add_argument("example", choices=sorted(EXAMPLES))
        if cmd == "build":
            p.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    try:
        if args.command == "list":
            result = sorted(EXAMPLES)
        else:
            result, payload = generate_example(ROOT, args.example)
            if args.command == "build":
                write_zip(args.output, result, payload)
    except (OSError, ValueError, KeyError, TypeError) as exc:
        parser.exit(2, f"forge_example: {exc}\n")
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
