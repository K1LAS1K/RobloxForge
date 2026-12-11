"""Build trusted original source examples with an explicitly installed Rojo CLI."""
import argparse
import hashlib
import json
import shutil
import subprocess
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path
from forge_pack import ROOT
from forge_example import EXAMPLES, generate_example
from forge_verify import path_valid

MAX_PLACE_BYTES = 32 * 1024 * 1024
ROJO_VERSION = "7.6.1"


def validate_place(data):
    """Basic structural checks for the output, not a Roblox runtime test."""
    if not data or len(data) > MAX_PLACE_BYTES:
        raise ValueError("missing or oversized place")
    lowered = data.lower()
    if b"<!doctype" in lowered or b"<!entity" in lowered:
        raise ValueError("unexpected XML declarations")
    root = ET.fromstring(data)
    if root.tag != "roblox":
        raise ValueError("not a Roblox XML place")
    classes = {}
    for item in root.iter("Item"):
        kind = item.attrib.get("class", "")
        classes[kind] = classes.get(kind, 0) + 1
    if not classes.get("Workspace") or not classes.get("ServerScriptService"):
        raise ValueError("missing required place services")
    if not classes.get("Script") or not classes.get("ModuleScript"):
        raise ValueError("missing original game scripts")
    return classes


def build_place(root, example, output, rojo=None, runner=subprocess.run):
    output = Path(output).expanduser().absolute()
    if output.suffix.lower() != ".rbxlx":
        raise ValueError("output must end in .rbxlx")
    if output.exists() or output.is_symlink():
        raise FileExistsError(str(output))
    if not output.parent.is_dir():
        raise ValueError("output parent directory does not exist")
    executable = Path(rojo).expanduser().resolve() if rojo else shutil.which("rojo")
    if executable is None or not Path(executable).is_file():
        raise ValueError("Rojo not found; install a trusted Rojo CLI or pass --rojo")
    executable = str(Path(executable).resolve())
    manifest, payload = generate_example(root, example)
    with tempfile.TemporaryDirectory(prefix="forge-place-") as tmp:
        temp = Path(tmp)
        for name, data in payload.items():
            if not path_valid(name):
                raise ValueError("unsafe generated path")
            dest = temp / name
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(data)
        result = runner([executable, "--version"], cwd=temp, check=True,
                        capture_output=True, text=True, timeout=15)
        version = result.stdout.strip()
        if version != "Rojo " + ROJO_VERSION:
            raise ValueError(f"expected Rojo {ROJO_VERSION}; got {version!r}")
        place = temp / "build.rbxlx"
        runner([executable, "build", "default.project.json", "-o", str(place)],
               cwd=temp, check=True, capture_output=True, text=True, timeout=90)
        if not place.is_file() or place.is_symlink() or place.stat().st_size > MAX_PLACE_BYTES:
            raise ValueError("Rojo did not produce a bounded regular place")
        data = place.read_bytes()
        classes = validate_place(data)
        # Exclusive creation, even if another process created the file while building.
        with output.open("xb") as handle:
            handle.write(data)
    return {"example": example, "projectVersion": manifest["projectVersion"],
            "rojoVersion": version, "output": str(output),
            "bytes": len(data), "sha256": hashlib.sha256(data).hexdigest(),
            "instanceClasses": classes,
            "notice": "Rojo build and basic XML structure only; Studio gameplay not tested."}


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("example", choices=sorted(EXAMPLES))
    p.add_argument("--output", type=Path, required=True)
    p.add_argument("--rojo", type=Path)
    a = p.parse_args()
    try:
        print(json.dumps(build_place(ROOT, a.example, a.output, a.rojo), indent=2))
    except (OSError, ValueError, KeyError, TypeError, ET.ParseError,
            subprocess.SubprocessError) as exc:
        p.exit(2, f"forge_place: {exc}\n")


if __name__ == "__main__":
    main()
