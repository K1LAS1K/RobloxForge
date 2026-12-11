# Offline module bundles

Run from the repository root (Python 3.10+):

    python tools/forge_pack.py remote-router store-adapter
    python tools/forge_pack.py resource-ledger cooldowns combo-state --output gameplay.zip

The first command prints a dependency-first manifest without writing files. The second writes a new ZIP with original module files, LICENSE and a manifest of SHA-256 hashes. It refuses overwrite, unknown IDs, cycles, invalid authority edges, third-party paths, symlinks, missing files and LFS pointers. No network or script execution.

Unzip into an inspection directory; preserve source paths and use the registry authority field to place modules in appropriate Studio/Rojo locations. Dependencies may need manual constructor injection (see contracts). This is **not** a Studio project, installer or runtime certification.

Optional --include-tests includes explicitly registered Luau CLI specs; shared specs may reference siblings not selected in your bundle. Select all relevant modules to execute shared specs. It does not execute them. Run tests from the full repository using tools/test_luau.py with the official CLI.

    python -m unittest discover -s tools -p test_forge_pack.py
