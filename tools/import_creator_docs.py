"""Import the exact reviewed Creator Docs ZIP's English text files, without executing any content."""
import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
import zipfile

ARCHIVE_SHA256 = '902d6954ebdcf6bec15baede2140982b386f094be848e4494b9717505ef001c4'
PREFIX = 'creator-docs-main/'
MAX_BYTES = 32 * 1024 * 1024


def git_hash(raw):
    return hashlib.sha1(b'blob ' + str(len(raw)).encode() + b'\0' + raw).hexdigest()


def prepare(archive):
    with archive.open('rb') as f:
        if hashlib.file_digest(f, 'sha256').hexdigest() != ARCHIVE_SHA256:
            raise ValueError('unreviewed archive SHA-256')
    records = {}
    total = 0
    with zipfile.ZipFile(archive) as z:
        for info in z.infolist():
            if info.is_dir() or not info.filename.startswith(PREFIX):
                continue
            rel = info.filename[len(PREFIX):]
            if rel not in ('LICENSE', 'LICENSE-CODE') and not (rel.startswith('content/en-us/') and rel.endswith(('.md', '.yaml'))):
                continue
            p = PurePosixPath(rel)
            if p.is_absolute() or '..' in p.parts or '\\' in rel or ':' in rel or str(p) != rel or rel in records:
                raise ValueError('unsafe or duplicate path: ' + rel)
            total += info.file_size
            if total > MAX_BYTES or info.file_size > 1024 * 1024:
                raise ValueError('size limit exceeded')
            raw = z.read(info)
            raw.decode('utf-8')
            if raw.startswith(b'version https://git-lfs.github.com/spec/v1'):
                raise ValueError('unexpected LFS pointer: ' + rel)
            records[rel] = raw
    if len(records) != 2271 or not {'LICENSE', 'LICENSE-CODE'} <= records.keys():
        raise ValueError('unexpected file inventory')
    return records


def run(archive, destination, apply=False):
    records = prepare(archive)
    dest = destination.resolve()
    manifest = {'archive': archive.name, 'archiveSHA256': ARCHIVE_SHA256, 'files': [dict(p=p, sha=git_hash(b), size=len(b)) for p,b in sorted(records.items())], 'rejected': []}
    manifest_bytes = (json.dumps(manifest, indent=2) + '\n').encode()
    output = dict(records, **{'manifest-bulk.json': manifest_bytes})
    for rel, raw in output.items():
        path = dest / rel
        if not path.resolve().is_relative_to(dest) or any(p.is_symlink() for p in [path, *path.parents] if p == dest or p.is_relative_to(dest)):
            raise ValueError('unsafe destination: ' + rel)
        if path.exists() and (not path.is_file() or path.read_bytes() != raw):
            raise ValueError('refusing to overwrite differing content: ' + rel)
    missing = sum(not (dest / rel).exists() for rel in output)
    if apply:
        for rel, raw in output.items():
            p = dest / rel
            p.parent.mkdir(parents=True, exist_ok=True)
            if not p.exists():
                with p.open('xb') as f:
                    f.write(raw)
    print(f'{len(records)} verified source files, {sum(map(len, records.values()))} bytes; {missing} new files; apply={apply}')


if __name__ == '__main__':
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('archive', type=Path)
    p.add_argument('--destination', type=Path, default=Path(__file__).resolve().parents[1] / 'knowledge/offline/creator-docs')
    p.add_argument('--apply', action='store_true', help='write files; default dry run')
    a = p.parse_args()
    run(a.archive, a.destination, a.apply)
