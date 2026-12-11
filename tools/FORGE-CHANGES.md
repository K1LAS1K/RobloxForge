# Forge Changes

    python forge.py snapshot --output baseline.json
    python forge.py diff baseline.json
    python forge.py diff baseline.json newer.json --check

Snapshots record registered source SHA-256, documented contract and spec hashes, paths, declared API strings, authority, dependencies, category, status, verification and genre membership. They exclude game assets, unregistered scripts and actual test results. Output never overwrites an existing file; the input snapshot limit is 4 MiB.

Diff compares metadata and hashes, lists additions/removals and changed fields, and follows reverse dependencies in both versions to identify indirect impact. Shared contract edits may flag several modules. The optional --check exits 1 for removed modules or changed declared API removals, source paths, authority, dependencies or implementation status. A source-only change still needs review even when --check passes. The tool does not infer semantic breaking changes, ABI compatibility, actual API reachability, data migration, test success or Studio compatibility. Snapshot hashes are not signatures. Imported snapshot paths are data only and never opened. No network or execution.
