"""Create local factual asset-reference indexes from the exact five supplied source snapshots."""
import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
import re
import subprocess
import zipfile
from asset_scan import scan

ROOT = Path(__file__).resolve().parents[1]
INDEX = ROOT / "knowledge/game-index"
SOURCES = json.loads((INDEX / "source-snapshots.json").read_text())["sources"]

def verify(archive, spec):
    rows = []
    names = set()
    total = 0
    with zipfile.ZipFile(archive) as z:
        for info in z.infolist():
            if info.is_dir(): continue
            root, sep, rel = info.filename.partition("/")
            path = PurePosixPath(rel)
            if not sep or not root or path.is_absolute() or ".." in path.parts or "\\" in rel or str(path) != rel or rel in names:
                raise ValueError("unsafe or duplicate member")
            names.add(rel)
            total += info.file_size
            if total > spec["bytes"] or len(names) > spec["files"] or info.file_size > 100_000_000:
                raise ValueError("unexpected archive bounds")
            with z.open(info) as f:
                digest = hashlib.file_digest(f, "sha256").hexdigest()
            rows.append((rel, info.file_size, digest))
    digest = hashlib.sha256("".join(f"{p}\t{n}\t{h}\n" for p,n,h in sorted(rows)).encode()).hexdigest()
    if len(rows) != spec["files"] or total != spec["bytes"] or digest != spec["manifest"]:
        raise ValueError("archive content does not match original user upload")
    return digest

def dump(path, obj):
    path.write_text(json.dumps(obj, ensure_ascii=True, separators=(",",":"))+"\n", encoding="utf-8")

def run(spec, cache, output, fetch):
    archive = cache / spec["archive"]
    if not archive.exists():
        if not fetch: raise FileNotFoundError(archive)
        if not re.fullmatch(r"[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+",spec["repo"]) or not re.fullmatch(r"[0-9a-f]{40}",spec["commit"]):
            raise ValueError("invalid pinned source")
        partial = archive.with_suffix(".part")
        subprocess.run(["curl","--fail","--location","--retry","2","--max-time","300","--max-filesize","500000000","https://codeload.github.com/"+spec["repo"]+"/zip/"+spec["commit"],"-o",str(partial)],check=True)
        partial.replace(archive)
    digest = verify(archive,spec)
    report = scan([archive])
    records = report["assets"]
    attempted = len(report["places"]) + len(report["errors"])
    if attempted != spec["places"]:
        raise ValueError("unexpected direct-place count")
    dst = output / spec["id"]
    dst.mkdir(parents=True,exist_ok=True)
    for f in dst.glob("assets-*.json"): f.unlink()
    files = []
    for i in range(0,len(records),1000):
        path = dst / f"assets-{i//1000+1:04}.json"
        dump(path,records[i:i+1000])
        files.append(path.name)
    dump(dst/"summary.json", {"source":spec,"verifiedManifest":digest,"parsedPlaces":len(report["places"]),"failedPlaces":len(report["errors"]),"uniqueLiteralIDs":len(records),"shards":files,"notice":"Unverified literal references only; property usage is not proof of content type, access, rights or safety. Do not auto-download or execute. No raw games or media distributed."})
    dump(dst/"places.json",report["places"])
    dump(dst/"errors.json",report["errors"])
    print(f"{spec['id']}: {len(report['places'])}/{attempted} direct places, {len(records)} IDs, {len(files)} shards",flush=True)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--archives",required=True,type=Path)
    parser.add_argument("--output",default=INDEX,type=Path)
    parser.add_argument("--group",choices=["small","large","all"],default="all")
    parser.add_argument("--fetch-pinned",action="store_true")
    args = parser.parse_args()
    args.archives.mkdir(parents=True,exist_ok=True)
    failures = []
    for spec in SOURCES:
        big=spec["id"]=="uncopylocked-library"
        if (args.group=="small" and big) or (args.group=="large" and not big): continue
        try:
            run(spec,args.archives,args.output,args.fetch_pinned)
        except Exception as exc:
            failures.append({"source":spec["id"],"error":str(exc)})
            print(f"{spec['id']}: failed verification or indexing: {exc}",flush=True)
    dump(args.output/f"import-{args.group}-failures.json",failures)
    if failures: raise SystemExit(1)

if __name__ == "__main__": main()
