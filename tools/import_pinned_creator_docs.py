"""Vendor the exact pinned Creator Docs text snapshot, not executable upstream code."""
import argparse
import hashlib
import json
import re
from pathlib import Path, PurePosixPath
import zipfile

COMMIT = "58e4f6c07df84e8235cca0f73fb869ca1661d618"
MANIFEST_SHA256 = "f54082ec14ea1234434be1b5645e7500484d2c12dba62df7c4f3ce9a0a007498"
UPLOADED_ZIP_SHA256 = "902d6954ebdcf6bec15baede2140982b386f094be848e4494b9717505ef001c4"

def load(archive):
    records = {}
    total = 0
    with zipfile.ZipFile(archive) as z:
        for info in z.infolist():
            if info.is_dir(): continue
            root, sep, rel = info.filename.partition("/")
            if not sep or root not in ("creator-docs-main", "creator-docs-" + COMMIT):
                raise ValueError("unexpected ZIP root")
            if rel not in ("LICENSE", "LICENSE-CODE") and not (rel.startswith("content/en-us/") and rel.endswith((".md", ".yaml"))):
                continue
            p = PurePosixPath(rel)
            if p.is_absolute() or str(p) != rel or ".." in p.parts or "\\" in rel or ":" in rel or rel in records:
                raise ValueError("invalid or duplicate path")
            total += info.file_size
            if total > 20_000_000 or info.file_size > 1_000_000:
                raise ValueError("size limit")
            raw = z.read(info)
            raw.decode("utf-8")
            if raw.startswith(b"version https://git-lfs.github.com/spec/v1"):
                raise ValueError("LFS pointer")
            records[rel] = raw
    entries = [dict(p=p, sha=hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest(), size=len(b)) for p,b in sorted(records.items())]
    digest = hashlib.sha256("".join(f"{e['p']}\t{e['sha']}\t{e['size']}\n" for e in entries).encode()).hexdigest()
    if len(entries) != 2271 or total != 18589999 or digest != MANIFEST_SHA256:
        raise ValueError("archive differs from the reviewed upload")
    return records, entries

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("archive", type=Path)
    p.add_argument("--destination", type=Path, default=Path(__file__).resolve().parents[1]/"knowledge/offline/creator-docs")
    p.add_argument("--apply", action="store_true")
    a = p.parse_args()
    records, entries = load(a.archive)
    # The upstream text contains two credential-shaped Slack webhook URLs.
    # Preserve source provenance but never publish the credential-shaped values.
    changed = []
    pattern = re.compile(rb"https://hooks\.slack\.com/services/[A-Za-z0-9_-]+/[A-Za-z0-9_-]+/[A-Za-z0-9_-]+")
    for entry in entries:
        p = entry["p"]
        raw, count = pattern.subn(b"https://hooks.slack.com/services/REDACTED", records[p])
        if count:
            entry["sourceSHA"] = entry["sha"]
            entry["sourceSize"] = entry["size"]
            entry["sha"] = hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()
            entry["size"] = len(raw)
            entry["redaction"] = "Slack webhook URL replaced by nonfunctional placeholder"
            records[p] = raw
            changed.append((p,count))
    expected = [("content/en-us/cloud/webhooks/webhook-notifications.md",1),("content/en-us/production/analytics/alerts.md",1)]
    if changed != expected:
        raise ValueError("unexpected credential redaction inventory")
    print("Redacted two credential-shaped URLs; source identity and transformed hashes recorded.")
    dest = a.destination.resolve()
    manifest = {"sourceCommit": COMMIT, "archiveSHA256": UPLOADED_ZIP_SHA256, "manifestSHA256": MANIFEST_SHA256, "files": entries, "rejected": []}
    output = dict(records)
    output["manifest-pinned.json"] = (json.dumps(manifest, indent=2)+"\n").encode()
    output["README.md"] = ("# Offline Roblox Creator Docs\n\nComplete English Markdown/YAML snapshot: 2,269 documents and two license files. Source: Roblox/creator-docs commit "+COMMIT+". Documentation CC BY 4.0; code MIT. Attribution: Roblox Corporation and contributors. Original text preserved except for two explicitly documented credential-shaped URL redactions. Manifest verified against the user-provided archive. Media and LFS pointers excluded. Some cross-references may be missing. This is a pinned snapshot; example snippets are not executable dependencies. See manifest-pinned.json for full provenance.\n").encode()
    for rel, raw in output.items():
        path = dest/rel
        if not path.resolve().is_relative_to(dest) or any(q.is_symlink() for q in (path,*path.parents) if q.is_relative_to(dest)):
            raise ValueError("unsafe destination")
        if path.exists() and (not path.is_file() or (rel!="README.md" and path.read_bytes()!=raw)):
            raise ValueError("different existing file: "+rel)
    if a.apply:
        for rel, raw in output.items():
            path=dest/rel
            path.parent.mkdir(parents=True,exist_ok=True)
            path.write_bytes(raw)
    print(f"Verified {len(entries)} source files, {sum(e.get('sourceSize',e['size']) for e in entries)} source bytes; apply={a.apply}")

if __name__=="__main__": main()
