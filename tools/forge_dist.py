"""Assemble all original examples into a downloadable local build distribution."""
import argparse
import hashlib
import json
import shutil
import subprocess
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path
from forge_pack import ROOT, write_zip
from forge_example import EXAMPLES, generate_example
from forge_place import build_place
from forge_verify import verify, unique_object

MAX_FILE = 64 * 1024 * 1024


def file_record(folder, name):
    path = folder / name
    if path.is_symlink() or not path.is_file() or path.stat().st_size > MAX_FILE:
        raise ValueError("missing or oversized distribution file: " + name)
    with path.open("rb") as stream:
        digest = hashlib.sha256()
        for chunk in iter(lambda: stream.read(65536), b""):
            digest.update(chunk)
    return {"path": name, "bytes": path.stat().st_size, "sha256": digest.hexdigest()}


def assemble(root, output, rojo=None, builder=build_place):
    root = Path(root).resolve()
    output = Path(output).expanduser().absolute()
    if output.exists() or output.is_symlink():
        raise FileExistsError(str(output))
    if not output.parent.is_dir():
        raise ValueError("distribution parent directory must exist")
    # Assemble everything away from the final destination. A failed build
    # never exposes a partially compiled distribution.
    with tempfile.TemporaryDirectory(prefix="forge-dist-", dir=output.parent) as temp:
        stage = Path(temp) / "distribution"
        stage.mkdir()
        records = []
        version = None
        for example in sorted(EXAMPLES):
            manifest, payload = generate_example(root, example)
            zip_name = example + ".zip"
            place_name = example + ".rbxlx"
            write_zip(stage / zip_name, manifest, payload)
            verify(stage / zip_name)
            report = builder(root, example, stage / place_name, rojo)
            if version is None:
                version = manifest["projectVersion"]
            if manifest["projectVersion"] != version or report["projectVersion"] != version:
                raise ValueError("distribution version mismatch")
            records.append({"id": example, "source": zip_name, "place": place_name,
                            "rojoVersion": report["rojoVersion"],
                            "instanceClasses": report["instanceClasses"]})
        shutil.copyfile(root / "LICENSE", stage / "LICENSE")
        (stage / "README.txt").write_text(
            "RobloxForge original example builds\n\n"
            "Open an .rbxlx in Roblox Studio for local testing.\n"
            "Use the matching .zip for editable Rojo source.\n"
            "No game was published. Rojo builds are not Studio playtests.\n"
            "The manifest and SHA256SUMS verify file integrity, not authenticity.\n",
            encoding="utf-8", newline="\n")
        entries = [file_record(stage, p.name) for p in sorted(stage.iterdir())]
        index = {"schemaVersion": 1, "projectVersion": version, "examples": records,
                 "files": entries, "notice": "Build outputs only; Studio gameplay not verified."}
        (stage / "distribution.json").write_text(json.dumps(index, indent=2) + "\n", encoding="utf-8")
        checksum_entries = entries + [file_record(stage, "distribution.json")]
        (stage / "SHA256SUMS").write_text(
            "".join(f"{e['sha256']}  {e['path']}\n" for e in checksum_entries), encoding="utf-8")
        # Exclusive destination creation; never replace a pre-existing directory.
        output.mkdir()
        try:
            for path in stage.iterdir():
                with path.open("rb") as src, (output / path.name).open("xb") as dst:
                    shutil.copyfileobj(src, dst)
        except OSError:
            # Preserve any partial destination for investigation, rather than
            # recursively deleting a path that might have been concurrently changed.
            raise
    return index


def check(folder):
    folder = Path(folder).resolve()
    manifest_path = folder / "distribution.json"
    if manifest_path.is_symlink() or not manifest_path.is_file() or manifest_path.stat().st_size > 1024 * 1024:
        raise ValueError("missing or oversized distribution manifest")
    with manifest_path.open("rb") as stream:
        raw = stream.read(1024 * 1024 + 1)
    if len(raw) > 1024 * 1024:
        raise ValueError("oversized distribution manifest")
    index = json.loads(raw, object_pairs_hook=unique_object)
    expected = {"LICENSE", "README.txt", *(x + suffix for x in EXAMPLES for suffix in (".zip", ".rbxlx"))}
    if index.get("schemaVersion") != 1 or {x["path"] for x in index["files"]} != expected:
        raise ValueError("unexpected distribution manifest")
    if len(index["files"]) != len(expected):
        raise ValueError("duplicate distribution entry")
    if {p.name for p in folder.iterdir()} != expected | {"distribution.json", "SHA256SUMS"}:
        raise ValueError("unexpected distribution files")
    if any(p.is_symlink() or not p.is_file() for p in folder.iterdir()):
        raise ValueError("nonregular distribution entry")
    for entry in index["files"]:
        if file_record(folder, entry["path"]) != entry:
            raise ValueError("distribution hash or size mismatch: " + entry["path"])
        if entry["path"].endswith(".zip"):
            verify(folder / entry["path"])
    records = index["files"] + [file_record(folder, "distribution.json")]
    expected_sums = "".join(f"{r['sha256']}  {r['path']}\n" for r in records)
    if (folder / "SHA256SUMS").read_text(encoding="utf-8") != expected_sums:
        raise ValueError("checksum list mismatch")
    return {"projectVersion": index["projectVersion"], "filesVerified": len(expected),
            "notice": "Internal consistency only; no source authentication or runtime test."}


def main():
    p = argparse.ArgumentParser(description=__doc__)
    sub = p.add_subparsers(dest="command", required=True)
    build = sub.add_parser("build")
    build.add_argument("--output", required=True, type=Path)
    build.add_argument("--rojo", type=Path)
    verify_parser = sub.add_parser("verify")
    verify_parser.add_argument("directory", type=Path)
    a = p.parse_args()
    try:
        result = assemble(ROOT, a.output, a.rojo) if a.command == "build" else check(a.directory)
    except (OSError, ValueError, KeyError, TypeError, ET.ParseError, subprocess.SubprocessError) as exc:
        p.exit(2, f"forge_dist: {exc}\n")
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
