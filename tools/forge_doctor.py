"""Audit a generated Forge Rojo starter directory against its manifest and local registry.

This intentionally accepts only the source layout produced by forge_project.py.
It never executes Lua, Rojo, network calls or project scripts.
"""
import argparse
import json
import hashlib
from pathlib import Path
from forge_pack import ROOT, read_local
from forge_project import generate
from forge_verify import unique_object, path_valid, MANIFEST

MAX_MANIFEST = 2 * 1024 * 1024
MAX_FILE = 64 * 1024 * 1024


def local_file(root, name, maximum=MAX_FILE):
    if not path_valid(name):
        raise ValueError("unsafe path: " + repr(name))
    target = root
    for part in Path(name).parts:
        target = target / part
        if target.is_symlink():
            raise ValueError("symlink: " + name)
    if not target.is_file() or not target.resolve().is_relative_to(root):
        raise ValueError("missing/unsafe file: " + name)
    if target.stat().st_size > maximum:
        raise ValueError("oversized file: " + name)
    with target.open("rb") as stream:
        content = stream.read(maximum + 1)
    if len(content) > maximum:
        raise ValueError("oversized file: " + name)
    return content


def inspect(project_root, registry_root=ROOT):
    root = Path(project_root).resolve()
    record = json.loads(local_file(root, MANIFEST, MAX_MANIFEST), object_pairs_hook=unique_object)
    if type(record.get("schemaVersion")) is not int or record["schemaVersion"] != 1:
        raise ValueError("unsupported manifest")
    requested = record.get("requested")
    if not isinstance(requested, list) or not requested or not all(isinstance(m, str) for m in requested):
        raise ValueError("invalid requested modules")
    project = json.loads(local_file(root, "default.project.json", MAX_MANIFEST), object_pairs_hook=unique_object)
    expected, payload = generate(registry_root, requested, project["name"])
    # Exact expected manifest verifies metadata, authority and dependency closure.
    if record != expected:
        raise ValueError("manifest differs from current trusted registry/project generator")
    actual = set()
    expected_files = set(payload) | {MANIFEST}
    for path in root.rglob("*"):
        if path.is_symlink():
            raise ValueError("symlink in starter")
        if path.is_file():
            actual.add(path.relative_to(root).as_posix())
            if len(actual) > len(expected_files):
                raise ValueError("unexpected files in starter")
    if actual != expected_files:
        raise ValueError("unexpected or missing starter files: " + repr(sorted(actual ^ expected_files)[:10]))
    for name, content in payload.items():
        local = local_file(root, name)
        if local != content:
            raise ValueError("modified starter file: " + name)
    return {"projectName": project["name"], "projectVersion": record["projectVersion"],
            "modulesVerified": len(record["modules"]), "filesVerified": len(payload),
            "notice": "Exact pristine generated starter only. No Rojo build, Studio execution or code safety certification."}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    args = parser.parse_args()
    try:
        result = inspect(args.directory)
    except (OSError, ValueError, KeyError, TypeError, AttributeError) as exc:
        parser.exit(2, f"forge_doctor: {exc}\n")
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
