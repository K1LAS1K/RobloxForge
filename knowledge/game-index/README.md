# Full local game asset reference index

The checked-in source-snapshots.json records the exact contents of all five user-supplied game-containing archives by SHA-256 manifest (excluding the ZIP's outer folder). The generation tool verifies those hashes before scanning. The workflow downloads only the pinned archive revisions and treats them as data, never runs game scripts or external asset requests. It commits factual numeric ID references, occurrence counts, example source paths, and parse coverage, not original games or scripts. Full ID records are split into JSON shards of at most 1,000 records for local use.

Each archive directory contains summary.json, places.json, errors.json and assets-NNNN.json. A directory is available only after its actual generated files are committed. The existing game-asset-references.json remains a manually categorized subset. Nested ZIP places are not included by this pipeline. Content, asset permissions, availability, and semantic safety are unverified. An ID is not an asset file; do not use IDs as arbitrary executable module references. No underlying remote assets are redistributed.

Maintainer offline use with original uploaded ZIPs:
`python tools/index_pinned_games.py --archives /path/to/zips`.
Native liblz4 and libzstd required for binary parsing. No dependency on those ZIPs for consumers of the resulting checked-in indexes.
