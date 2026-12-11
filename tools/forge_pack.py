"""Plan or export selected original modules and transitive dependencies, entirely offline."""
import argparse
import hashlib
import json
import re
import zipfile
from pathlib import Path, PurePosixPath

ROOT = Path(__file__).resolve().parents[1]
ID = re.compile(r"[a-z0-9][a-z0-9-]{0,63}\Z")
PART = re.compile(r"[A-Za-z0-9_.-]+\Z")


def read_local(root, relative, module=False):
    if not isinstance(relative, str):
        raise ValueError("path must be a string")
    path = PurePosixPath(relative)
    if (not path.parts or path.is_absolute() or path.as_posix() != relative
            or any(p in (".", "..") or not PART.fullmatch(p) for p in path.parts)):
        raise ValueError("unsafe path: " + relative)
    if module and (path.parts[0] not in ("library", "src")
                   or "third-party" in path.parts or path.suffix != ".luau"):
        raise ValueError("not an original module: " + relative)
    target = root
    for part in path.parts:
        target = target / part
        if target.is_symlink():
            raise ValueError("symlink forbidden: " + relative)
    if not target.is_file() or not target.resolve().is_relative_to(root.resolve()):
        raise ValueError("missing/unsafe file: " + relative)
    data = target.read_bytes()
    if data.startswith(b"version https://git-lfs.github.com/spec/v1"):
        raise ValueError("LFS pointer, not local payload: " + relative)
    return data


def plan(root, requested, include_tests=False):
    root = Path(root).resolve()
    if not requested:
        raise ValueError("select at least one module")
    registry = json.loads(read_local(root, "registry.json"))
    if registry.get("schemaVersion") != 1:
        raise ValueError("unsupported registry schema")
    modules = {}
    paths = set()
    for m in registry["modules"]:
        mid = m["id"]
        if not isinstance(mid, str) or not ID.fullmatch(mid) or mid in modules:
            raise ValueError("invalid/duplicate module id: " + str(mid))
        path = m["path"]
        if path.casefold() in paths:
            raise ValueError("duplicate module path: " + path)
        paths.add(path.casefold())
        modules[mid] = m

    visiting, done, ordered = set(), set(), []
    def visit(mid):
        if mid in done:
            return
        if mid in visiting:
            raise ValueError("dependency cycle at " + mid)
        if mid not in modules:
            raise ValueError("unknown module: " + mid)
        m = modules[mid]
        if m.get("status") not in ("implemented", "implemented-example"):
            raise ValueError("module not implemented: " + mid)
        if m.get("authority") not in ("server", "client", "shared"):
            raise ValueError("unknown authority: " + mid)
        deps = m.get("dependencies", [])
        if not isinstance(deps, list) or any(not isinstance(d, str) for d in deps):
            raise ValueError("invalid dependencies: " + mid)
        visiting.add(mid)
        for dep in sorted(set(deps)):
            visit(dep)
            # A client/shared consumer cannot depend on server-private code.
            allowed = {"server": {"server", "shared"}, "client": {"client", "shared"}, "shared": {"shared"}}
            if modules[dep]["authority"] not in allowed[m["authority"]]:
                raise ValueError("authority boundary: " + mid + " -> " + dep)
        visiting.remove(mid)
        done.add(mid)
        ordered.append(m)

    for mid in sorted(set(requested)):
        visit(mid)
    payload = {"LICENSE": read_local(root, "LICENSE")}
    for m in ordered:
        path = m["path"]
        payload[path] = read_local(root, path, module=True)
        if include_tests and m.get("testEnvironment") == "luau-cli" and m.get("test"):
            test = m["test"]
            if (PurePosixPath(test).parent != PurePosixPath(path).parent
                    or not test.endswith(".spec.luau")):
                raise ValueError("invalid test path: " + test)
            payload[test] = read_local(root, test, module=True)
    manifest = {
        "schemaVersion": 1,
        "projectVersion": registry.get("projectVersion"),
        "requested": sorted(set(requested)),
        "modules": ordered,
        "files": [{"path": path, "bytes": len(data), "sha256": hashlib.sha256(data).hexdigest()}
                  for path, data in sorted(payload.items())],
        "notice": "Source bundle only. No automatic Roblox installation or third-party payload. "
                  "Respect authority, review API contracts, and test in Studio."
    }
    return manifest, payload


def write_zip(output, manifest, payload):
    # Never overwrite an existing output. Fixed timestamps and ordered names.
    members = dict(payload)
    members["forge-manifest.json"] = (json.dumps(manifest, indent=2, sort_keys=True) + "\n").encode()
    with zipfile.ZipFile(output, "x", compression=zipfile.ZIP_DEFLATED) as archive:
        for path, data in sorted(members.items()):
            info = zipfile.ZipInfo(path, (1980, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            info.create_system = 3
            info.external_attr = 0o100644 << 16
            archive.writestr(info, data)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("modules", nargs="+", help="Module IDs from registry.json")
    parser.add_argument("--include-tests", action="store_true", help="Include registered pure CLI specs (see note)")
    parser.add_argument("--output", type=Path, help="Write a new ZIP; omit for dry-run JSON")
    args = parser.parse_args()
    try:
        manifest, payload = plan(ROOT, args.modules, args.include_tests)
        if args.output:
            write_zip(args.output, manifest, payload)
    except (OSError, ValueError, KeyError, TypeError) as exc:
        parser.exit(2, f"forge_pack: {exc}\n")
    print(json.dumps(manifest, indent=2))


if __name__ == "__main__":
    main()
