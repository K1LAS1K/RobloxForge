# Reproducible source archive security survey

Run on a local isolated Linux environment: install Python dependencies `lz4` and `defusedxml`, and system library `libzstd.so.1`. Then run `python tools/audit_source_archive.py 'Biggest_Uncopylocked_Roblox_Games_Library-main(1).zip' --output local-audit.json`. No raw place is extracted or executed. Output contains file paths, hashes, counts and signal names, not script bodies. File and chunk size caps apply; XML DTD/entities/external references prohibited. One nested ZIP level supported.

Actual run against revision c2399c10ce929d0dee8b881645b9943ea67b2b1c: 779/779 hashed, 495 binary and 261 XML entries parsed, 23 failed on invalid XML character references. Among successful parses, 333 files had one or more listed lexical or linked-source signals; 423 had none. 212,154 script slots counted, including 209,641 nonempty sources. Three internal duplicate groups. See [summary](archive-audit-summary.json) and [parse failures](archive-parse-failures.json). Signals can be legitimate; obfuscation and unsupported representations can evade them. Do not use this scanner as automatic authorization to import or execute code. Each original script, linked reference, object, asset and rights chain requires separate inspection. Failed parses are not cleared. Native decompression must be isolated and dependencies trusted.

This survey is independent of the coverage ledger; no scan result increments imported game counts. Full per-file JSON can be regenerated from the archive.

## Recovery queue
Run `python tools/plan_archive_recovery.py local-audit.json --output recovery-queue.json` after the offline audit. Joins every large-library source path and known hash, prioritizes named creator permission candidates and scriptless sources, separates malformed files and code signals, and never treats scan results as import approval. Queue execution pending in a local clone.

## Second recovery pass queue result
The local projected-ledger reproduction of the queue algorithm completed against the actual saved audit, with the ordered-path fingerprint and known source-hash fingerprint matching the current GitHub intake ledger. See `recovery-queue-summary.json`. 708 records remain without derivatives or counterparts: 10 creator-permission review, 25 scriptless rights review, 370 code and rights review, 281 lexical signal review, 22 parse quarantine. One of the original 23 malformed entries already has a separately tracked derivative. No automatic approval. The actual checked-in planner still requires execution from a full local clone.

## Updated queue
Six confirmed new source-derived records moved from prior queue. 702 remain: 5 permission candidates, 25 scriptless rights review, 370 code and rights review, 280 signal review, 22 parse quarantine. New geometry verification: `python tools/verify_gamerkreep_geometry.py` in repository clone. Source manifests carry packed SHA-256; local source data FNV matched committed geometry. Full clone verifier and Studio execution pending.

## Community creator-release recovery
Five additional source-associated entries moved into the source-derived category; 693 unmatched records remain: 1 named permission candidate with third-party rights blocker, 25 scriptless rights review, 369 code and rights review, 276 signal review, 22 parse quarantine. Five XML files and their embedded scripts, block coordinates, rotation matrices, colors and packed fingerprints were checked from committed contents. Extended `tools/verify_gamerkreep_geometry.py` to cover `games/community-releases` and optional client scripts. Full local clone verifier and Studio pending.
