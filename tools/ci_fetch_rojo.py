"""CI-only bootstrap for explicitly pinned official Rojo binaries."""
import argparse
import hashlib
import io
import platform
import stat
import urllib.request
import zipfile
from pathlib import Path
from forge_place import ROJO_VERSION

PINNED = {
    ("Linux", "x86_64"): ("linux-x86_64", "a9542a713036897fdbd0173e7a105ea409658333133c949025fcb6f1a7ca909d", "rojo"),
    ("Windows", "AMD64"): ("windows-x86_64", "e1c9a78193c609720f3afb38057d3909ed483ecbf5e9e3541313ba0dcbc4f1f8", "rojo.exe"),
    ("Darwin", "arm64"): ("macos-aarch64", "0755a2cb8a0d8a49d05f9253aba8dd3858fd3474896193bca5a2ffa96c570047", "rojo"),
    ("Darwin", "x86_64"): ("macos-x86_64", "31270fa738e8ae41f16bbdf5a853e6ba0c6de32f8e050f2e7be37b3382fe5e64", "rojo"),
}
MAX_DOWNLOAD = 10_000_000
MAX_EXECUTABLE = 40_000_000


def unpack(data, expected, name, output):
    if len(data) > MAX_DOWNLOAD or hashlib.sha256(data).hexdigest() != expected:
        raise ValueError("Rojo archive SHA-256 mismatch or size exceeded")
    with zipfile.ZipFile(io.BytesIO(data)) as archive:
        candidates = [i for i in archive.infolist() if i.filename == name]
        if len(candidates) != 1:
            raise ValueError("missing or duplicate executable")
        info = candidates[0]
        if (info.is_dir() or info.flag_bits & 1 or not 0 < info.file_size <= MAX_EXECUTABLE
                or stat.S_IFMT(info.external_attr >> 16) not in (0, stat.S_IFREG)):
            raise ValueError("invalid executable archive member")
        with archive.open(info) as stream:
            binary = stream.read(MAX_EXECUTABLE + 1)
        if len(binary) != info.file_size:
            raise ValueError("unexpected executable size")
    target = Path(output)
    with target.open("xb") as stream:
        stream.write(binary)
    if platform.system() != "Windows":
        target.chmod(0o700)
    return target


def fetch(output):
    key = (platform.system(), platform.machine())
    if key not in PINNED:
        raise ValueError("unsupported CI architecture: " + repr(key))
    asset, digest, name = PINNED[key]
    filename = f"rojo-{ROJO_VERSION}-{asset}.zip"
    url = f"https://github.com/rojo-rbx/rojo/releases/download/v{ROJO_VERSION}/{filename}"
    output = Path(output)
    if output.name != name:
        raise ValueError("expected output basename " + name)
    if output.exists() or output.is_symlink():
        raise FileExistsError(str(output))
    request = urllib.request.Request(url, headers={"User-Agent": "RobloxForge-CI"})
    with urllib.request.urlopen(request, timeout=60) as response:
        data = response.read(MAX_DOWNLOAD + 1)
    return unpack(data, digest, name, output)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    try:
        print(fetch(args.output))
    except (OSError, ValueError, zipfile.BadZipFile) as exc:
        parser.exit(2, f"ci_fetch_rojo: {exc}\n")


if __name__ == "__main__":
    main()
