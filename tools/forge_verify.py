"""Verify a Forge Pack/Project ZIP manifest without extracting or executing files."""
import argparse
import hashlib
import json
import re
import stat
import zipfile
from pathlib import Path, PurePosixPath

MANIFEST = "forge-manifest.json"
MAX_FILES = 2048
MAX_BYTES = 64 * 1024 * 1024
MAX_MANIFEST = 2 * 1024 * 1024
PART = re.compile(r"[A-Za-z0-9_.-]+\Z")
HASH = re.compile(r"[a-f0-9]{64}\Z")
RESERVED = {"CON", "PRN", "AUX", "NUL", *(f"COM{i}" for i in range(1, 10)),
            *(f"LPT{i}" for i in range(1, 10))}


def path_valid(name):
    if not isinstance(name, str) or not name or len(name) > 240:
        return False
    path = PurePosixPath(name)
    return (not path.is_absolute() and path.as_posix() == name
            and bool(path.parts)
            and all(PART.fullmatch(p) and p not in (".", "..")
                    and not p.endswith(".") and p.split(".")[0].upper() not in RESERVED
                    for p in path.parts))


def unique_object(pairs):
    obj = {}
    for key, value in pairs:
        if key in obj:
            raise ValueError("duplicate JSON key: " + key)
        obj[key] = value
    return obj


def verify(path):
    with zipfile.ZipFile(path) as z:
        infos = z.infolist()
        if not 1 <= len(infos) <= MAX_FILES:
            raise ValueError("archive entry limit")
        total = 0
        by_name = {}
        folded = set()
        for info in infos:
            name = info.filename
            mode = (info.external_attr >> 16) & 0xFFFF
            if (not path_valid(name) or name != info.orig_filename
                    or info.is_dir() or stat.S_IFMT(mode) not in (0, stat.S_IFREG)
                    or info.flag_bits & 1
                    or info.compress_type not in (zipfile.ZIP_STORED, zipfile.ZIP_DEFLATED)):
                raise ValueError("unsafe archive member: " + repr(name))
            if name.casefold() in folded:
                raise ValueError("duplicate archive member: " + name)
            folded.add(name.casefold())
            by_name[name] = info
            total += info.file_size
            if total > MAX_BYTES:
                raise ValueError("uncompressed size limit")
        for name in folded:
            for parent in PurePosixPath(name).parents:
                if parent.as_posix() in folded:
                    raise ValueError("file/directory collision: " + name)
        if MANIFEST not in by_name or by_name[MANIFEST].file_size > MAX_MANIFEST:
            raise ValueError("missing/oversized manifest")
        with z.open(by_name[MANIFEST]) as stream:
            raw = stream.read(MAX_MANIFEST + 1)
        if len(raw) > MAX_MANIFEST:
            raise ValueError("oversized manifest")
        data = json.loads(raw, object_pairs_hook=unique_object)
        if not isinstance(data, dict) or type(data.get("schemaVersion")) is not int or data["schemaVersion"] != 1:
            raise ValueError("unsupported manifest")
        rows = data.get("files")
        if not isinstance(rows, list) or len(rows) != len(infos) - 1:
            raise ValueError("manifest file count")
        declared = set()
        for row in rows:
            if not isinstance(row, dict):
                raise ValueError("invalid file record")
            name, size, digest = row.get("path"), row.get("bytes"), row.get("sha256")
            if (not path_valid(name) or name == MANIFEST or name in declared
                    or name not in by_name or type(size) is not int or size < 0
                    or size != by_name[name].file_size
                    or not isinstance(digest, str) or not HASH.fullmatch(digest)):
                raise ValueError("invalid file record: " + repr(name))
            declared.add(name)
            actual = hashlib.sha256()
            length = 0
            with z.open(by_name[name]) as stream:
                while chunk := stream.read(65536):
                    length += len(chunk)
                    if length > size:
                        raise ValueError("member exceeds declared size: " + name)
                    actual.update(chunk)
            if length != size or actual.hexdigest() != digest:
                raise ValueError("hash/size mismatch: " + name)
        if declared != set(by_name) - {MANIFEST} or "LICENSE" not in declared:
            raise ValueError("unlisted member or missing license")
        return {"filesVerified": len(declared), "payloadBytes": total - len(raw),
                "projectVersion": data.get("projectVersion"),
                "notice": "Internal consistency only; not a signature, source authentication or code safety review."}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path)
    args = parser.parse_args()
    try:
        result = verify(args.archive)
    except (OSError, ValueError, TypeError, RuntimeError, zipfile.BadZipFile) as exc:
        parser.exit(2, f"forge_verify: {exc}\n")
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
