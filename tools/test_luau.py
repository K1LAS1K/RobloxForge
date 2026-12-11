"""Compile registered original modules and run unique explicitly tagged pure CLI specs."""
import argparse
import json
import subprocess
from pathlib import Path
from forge_pack import ROOT, plan, read_local


def prepare(root):
    root = Path(root).resolve()
    registry = json.loads(read_local(root, "registry.json"))
    ids = [m["id"] for m in registry["modules"]]
    manifest, _ = plan(root, ids)
    sources = []
    specs = {}
    for module in manifest["modules"]:
        source = module["path"]
        sources.append((module["id"], root / source))
        test = module.get("test")
        environment = module.get("testEnvironment")
        if environment not in (None, "luau-cli", "roblox-engine"):
            raise ValueError("unknown test environment: " + module["id"])
        if environment and not test:
            raise ValueError("missing test: " + module["id"])
        if test:
            read_local(root, test, module=True)
            if Path(test).parent != Path(source).parent or not test.endswith(".spec.luau"):
                raise ValueError("invalid spec path: " + test)
        if environment == "luau-cli":
            specs.setdefault(root / test, []).append(module["id"])
    return sources, specs


def run(root, cli, compiler):
    root = Path(root).resolve()
    sources, specs = prepare(root)
    for _, source in sources:
        subprocess.run([str(compiler), str(source)], check=True, stdout=subprocess.DEVNULL,
                       timeout=15, cwd=root)
    for spec, ids in specs.items():
        subprocess.run([str(cli), str(spec)], check=True, timeout=15, cwd=spec.parent)
        print(", ".join(ids), ": CLI spec passed", flush=True)
    result = {"compiledModules": len(sources), "uniquePassedSpecs": len(specs),
              "modulesWithPassedSpecs": sum(len(ids) for ids in specs.values()),
              "notice": "No Roblox Studio execution."}
    print(json.dumps(result, indent=2))
    return result


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--luau", required=True, type=Path)
    p.add_argument("--compiler", required=True, type=Path)
    a = p.parse_args()
    run(ROOT, a.luau.resolve(), a.compiler.resolve())


if __name__ == "__main__":
    main()
