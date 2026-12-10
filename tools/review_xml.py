"""Offline XML Roblox place/model inspection. No game execution or network."""
import argparse
import collections
import json
import re
import zipfile
import xml.etree.ElementTree as ET
from pathlib import Path

MAX_BYTES = 64 * 1024 * 1024
SIGNALS = {
    "numeric_require": r"\brequire\s*\(\s*\d+",
    "dynamic_eval": r"\bloadstring\s*\(",
    "http": r"\bHttpService\b|\bHttpGet\b|\bHttpPost\b",
    "asset_loader": r"\bInsertService\b|\bLoadAsset\b|\bGetObjects\b",
    "legacy_physics": r"\bBody(?:Velocity|Position|Gyro|Force|Thrust)\b",
}
SCRIPT_CLASSES = {"Script", "LocalScript", "ModuleScript"}


def read_input(path, member=None):
    if member is None:
        with Path(path).open("rb") as f:
            raw = f.read(MAX_BYTES + 1)
    else:
        with zipfile.ZipFile(path) as z:
            info = z.getinfo(member)
            if info.file_size > MAX_BYTES:
                raise ValueError("archive member too large")
            with z.open(info) as f:
                raw = f.read(MAX_BYTES + 1)
    if len(raw) > MAX_BYTES:
        raise ValueError("input too large")
    if raw.startswith(b"version https://git-lfs.github.com/spec/v1"):
        raise ValueError("Git LFS pointer, not a real asset")
    if b"<!DOCTYPE" in raw.upper() or b"<!ENTITY" in raw.upper():
        raise ValueError("XML declarations with DTD/entities are not allowed")
    if not raw.lstrip(b"\xef\xbb\xbf \r\n\t").startswith(b"<") or raw.startswith(b"<roblox!"):
        raise ValueError("binary place unsupported by this XML tool")
    return raw


def audit(raw):
    root = ET.fromstring(raw)
    if root.tag != "roblox":
        raise ValueError("not a Roblox XML root")
    classes = collections.Counter()
    scripts = []
    for index, item in enumerate(root.iter("Item")):
        cls = item.get("class", "unknown")
        classes[cls] += 1
        if cls not in SCRIPT_CLASSES:
            continue
        name = item.findtext('./Properties/string[@name="Name"]') or cls
        source = next((p.text or "" for p in item.findall("./Properties/*") if p.get("name") == "Source" and p.tag in {"string", "ProtectedString"}), "")
        flags = [k for k, v in SIGNALS.items() if re.search(v, source, re.I)]
        scripts.append({"itemIndex": index, "class": cls, "name": name, "sourceLength": len(source), "signals": flags})
    return {"classCounts": dict(sorted(classes.items())), "scripts": scripts,
            "warning": "Heuristic signals only; no semantic or runtime clearance. Empty/unsupported Source is not verified."}


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("path")
    p.add_argument("--member", help="Exact member of a ZIP archive; read without extraction")
    args = p.parse_args()
    try:
        print(json.dumps(audit(read_input(args.path, args.member)), indent=2))
    except (OSError, ValueError, KeyError, ET.ParseError, zipfile.BadZipFile) as e:
        p.exit(2, f"Review failed: {e}\n")


if __name__ == "__main__":
    main()
