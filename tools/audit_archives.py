"""Read-only corpus audit. Python 3.10+, lxml, native liblz4/libzstd.
Do not open or execute imported places. Legacy XML normalization is for analysis only.
"""
import argparse
from collections import Counter
import hashlib
import io
import json
from pathlib import Path
import re
import struct
import zipfile

from lxml import etree
from review_binary import decompress, string, MAX_CHUNK, MAX_TOTAL

SCRIPT_CLASSES = {"Script", "LocalScript", "ModuleScript", "CoreScript"}
ASSET_CLASSES = set("Model MeshPart SpecialMesh Sound Animation KeyframeSequence ParticleEmitter Beam Trail Decal Texture SurfaceAppearance ScreenGui BillboardGui SurfaceGui Tool Accessory Terrain Part UnionOperation PointLight SpotLight SurfaceLight Fire Smoke Sparkles".split())
PATTERNS = {k: re.compile(v, re.I) for k, v in {
    "numeric_require": r"\brequire\s*\(?\s*\d+",
    "dynamic_eval": r"\bloadstring\s*\(",
    "http": r"\b(?:HttpService|HttpGet|HttpPost|RequestAsync)\b",
    "asset_loader": r"\b(?:InsertService|LoadAsset|GetObjects)\b",
    "environment": r"\b(?:getfenv|setfenv)\s*\(",
    "encoded_string": r"\bstring\s*\.\s*char\s*\(",
    "remote": r"\b(?:OnServerEvent|OnServerInvoke|FireServer|InvokeServer)\b",
    "data": r"\bDataStoreService\b",
    "teleport": r"\bTeleportService\b",
    "purchase": r"\b(?:MarketplaceService|PromptPurchase|PromptProductPurchase)\b",
}.items()}
EXTENSIONS = {".rbxl", ".rbxlx", ".rbxm", ".rbxmx"}
LFS = b"version https://git-lfs.github.com/spec/v1"

def binary(raw):
    if len(raw) < 32 or not raw.startswith(b"<roblox!\x89\xff\r\n\x1a\n"):
        raise ValueError("invalid binary header")
    classes, counts, sources = {}, Counter(), []
    linked, offset, total, end = 0, 32, 0, False
    while offset < len(raw):
        tag, compressed, size, _ = struct.unpack_from("<4sIII", raw, offset)
        offset += 16
        length = compressed or size
        total += size
        if length > len(raw) - offset or size > MAX_CHUNK or total > MAX_TOTAL:
            raise ValueError("chunk bounds")
        payload = raw[offset:offset + length]
        offset += length
        if tag == b"END\0":
            end = True
            break
        if tag not in (b"INST", b"PROP"):
            continue
        b = decompress(payload, size) if compressed else payload
        ident = struct.unpack_from("<I", b)[0]
        name, p = string(b, 4)
        if tag == b"INST":
            cls = name.decode("utf8", "replace")
            count = struct.unpack_from("<I", b, p + 1)[0]
            if ident in classes:
                raise ValueError("duplicate class id")
            classes[ident] = (cls, count)
            counts[cls] += count
        elif name in (b"Source", b"LinkedSource") and ident in classes and classes[ident][0] in SCRIPT_CLASSES:
            if b[p] != 1:
                continue
            p += 1
            count = classes[ident][1]
            if count > (len(b) - p) // 4:
                raise ValueError("invalid string count")
            for _ in range(count):
                value, p = string(b, p)
                if name == b"Source":
                    sources.append(value.decode("utf8", "replace"))
                elif value.strip():
                    linked += 1
    if not end:
        raise ValueError("missing END")
    return counts, sources, linked

def normalize_legacy_xml(raw):
    def repl(m):
        value = m.group(1)
        number = int(value[1:], 16) if value.lower().startswith(b"x") else int(value)
        return b"&#xfffd;" if number < 32 and number not in (9, 10, 13) else m.group(0)
    return re.sub(rb"&#(x[0-9A-Fa-f]+|[0-9]+);", repl, raw)

def xml(raw):
    if re.search(br"<!\s*(?:DOCTYPE|ENTITY)", raw, re.I):
        raise ValueError("DTD/entity not allowed")
    def parse(data):
        return etree.fromstring(data, parser=etree.XMLParser(resolve_entities=False, no_network=True, huge_tree=True))
    normalized = False
    try:
        root = parse(raw)
    except etree.XMLSyntaxError:
        fixed = normalize_legacy_xml(raw)
        if fixed == raw:
            raise
        root = parse(fixed)
        normalized = True
    if root.tag != "roblox":
        raise ValueError("invalid Roblox XML root")
    counts, sources, linked = Counter(), [], 0
    for item in root.iter("Item"):
        cls = item.get("class", "?")
        counts[cls] += 1
        if cls not in SCRIPT_CLASSES:
            continue
        for prop in item.xpath('./Properties/*[@name="Source" or @name="LinkedSource"]'):
            if prop.get("name") == "Source" and prop.tag in ("string", "ProtectedString"):
                sources.append(prop.text or "")
            elif prop.get("name") == "LinkedSource" and "".join(prop.itertext()).strip() not in ("", "null"):
                linked += 1
    return counts, sources, linked, normalized

def inspect(raw):
    if raw.startswith(b"<roblox!"):
        counts, sources, linked = binary(raw)
        normalized = False
    else:
        counts, sources, linked, normalized = xml(raw)
    nonempty = [s for s in sources if s.strip()]
    signals = Counter(k for s in nonempty for k, rx in PATTERNS.items() if rx.search(s))
    return dict(script_slots=sum(counts[c] for c in SCRIPT_CLASSES), readable_slots=len(sources),
                nonempty_scripts=len(nonempty), linked_sources=linked, signals=dict(signals),
                classes={k: counts[k] for k in sorted(ASSET_CLASSES) if counts[k]},
                instances=sum(counts.values()), xml_inventory_normalized=normalized)

def scan(z, archive, rows, errors, lfs, prefix="", depth=0):
    for info in z.infolist():
        name = info.filename
        ext = Path(name).suffix.lower()
        nested = ext == ".zip" and depth == 0 and "Ruddev" in name
        if ext not in EXTENSIONS and not nested:
            continue
        path = prefix + name
        try:
            if info.file_size > MAX_CHUNK:
                raise ValueError("member exceeds limit")
            raw = z.read(info)
            if raw.startswith(LFS):
                lfs.append([archive, path])
                continue
            if nested:
                with zipfile.ZipFile(io.BytesIO(raw)) as inner:
                    scan(inner, archive, rows, errors, lfs, path + "!/", depth + 1)
                continue
            rows.append(dict(archive=archive, path=path, size=len(raw), sha256=hashlib.sha256(raw).hexdigest(), **inspect(raw)))
        except (OSError, ValueError, IndexError, struct.error, zipfile.BadZipFile, etree.XMLSyntaxError) as e:
            errors.append([archive, path, str(e)[:300]])

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("archives", nargs="+", type=Path)
    p.add_argument("--output", required=True, type=Path)
    args = p.parse_args()
    rows, errors, lfs, archives = [], [], [], []
    for path in sorted(args.archives):
        with path.open("rb") as stream:
            digest = hashlib.file_digest(stream, "sha256").hexdigest()
        with zipfile.ZipFile(path) as z:
            files = [i for i in z.infolist() if not i.is_dir()]
            archives.append(dict(archive=path.name, entries=len(files),
                                 uncompressed_bytes=sum(i.file_size for i in files),
                                 extensions=dict(Counter(Path(i.filename).suffix.lower() for i in files)),
                                 sha256=digest))
            scan(z, path.name, rows, errors, lfs)
    rows.sort(key=lambda r: (r["archive"], r["path"]))
    result = dict(rows=rows, errors=errors, lfs=lfs, archives=archives,
                  scope_note="Static inventory only; class counts are instances, not exportable assets. Pattern matches are not malware verdicts. Original bytes hashed before normalization. No game execution.")
    with args.output.open("x", encoding="utf-8") as stream:
        json.dump(result, stream, ensure_ascii=False)
    print(json.dumps(dict(places_and_models=len(rows), errors=len(errors), lfs=len(lfs)), indent=2))
    return 1 if errors else 0

if __name__ == "__main__":
    raise SystemExit(main())
