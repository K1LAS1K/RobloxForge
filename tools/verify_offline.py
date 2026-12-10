"""Verify the Git blob hashes of locally vendored Creator Docs."""
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "knowledge/offline/creator-docs"
def main():
    total = 0
    errors = []
    for manifest in sorted(ROOT.glob("manifest-*.json")):
        data = json.loads(manifest.read_text(encoding="utf-8"))
        for entry in data["files"]:
            path = (ROOT / entry["p"]).resolve()
            if not path.is_relative_to(ROOT.resolve()) or not path.is_file():
                errors.append(entry["p"] + ": missing or invalid path")
                continue
            raw = path.read_bytes()
            digest = hashlib.sha1(b"blob " + str(len(raw)).encode() + b"\0" + raw).hexdigest()
            if digest != entry["sha"] or len(raw) != entry["size"]:
                errors.append(entry["p"] + ": hash or length mismatch")
            total += 1
    print(f"Checked {total} files; {len(errors)} mismatches")
    for error in errors:
        print(error)
    return 1 if errors or not total else 0

if __name__ == "__main__":
    raise SystemExit(main())
