"""RobloxForge unified offline CLI. Python 3.10+, standard library only."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent / "tools"))
from forge_cli import main

if __name__ == "__main__":
    raise SystemExit(main())
