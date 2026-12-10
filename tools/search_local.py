"""Search the checked-in knowledge base and asset registry; no network."""
import argparse
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("query", nargs="+")
    parser.add_argument("--limit", type=int, default=20)
    args = parser.parse_args()
    terms = [q.casefold() for q in args.query]
    matches = []
    for base in ("knowledge", "library", "assets", "src", "games", "templates", "tools"):
        for p in (ROOT / base).rglob("*"):
            if not p.is_file() or p.suffix.lower() not in {".json", ".md", ".yaml", ".lua", ".luau", ".rbxmx", ".obj"}:
                continue
            if p.stat().st_size > 2_000_000:
                continue
            rel = p.relative_to(ROOT).as_posix()
            body = p.read_text(encoding="utf-8", errors="replace")
            hay = (rel + "\n" + body).casefold()
            if all(t in hay for t in terms):
                score = sum(10 * (t in rel.casefold()) + min(hay.count(t), 10) for t in terms)
                matches.append((-score, rel))
    for _, path in sorted(matches)[:max(0,args.limit)]:
        print(path)

if __name__ == "__main__":
    main()
