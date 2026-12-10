# Local developer tools

Python 3.10+; standard library only. Run from the clone:

- python tools/search_local.py inventory
- python tools/search_local.py RemoteEvent security
- python tools/verify_offline.py

Search is local text search, not a semantic index or an installer. The verification tool checks actual local bytes against archive-derived Git blob hashes. Neither tool executes Roblox code. Local execution of these scripts in the cloned repo has not yet been performed.

## XML place review
Run `python tools/review_xml.py file.rbxmx` or `python tools/review_xml.py archive.zip --member exact/path.rbxl`. The tool rejects binary places, oversized inputs, Git LFS pointers and DTD/entity declarations; it never extracts a ZIP member to disk. Results are inspection leads, not safe-to-execute decisions. Run tests with `python tools/test_review_xml.py`.

Local smoke check on the uploaded Crossroads XML: 48 script instances (all three script classes counted), 45 distinct instance classes, six scripts with legacy physics signals and no matches for the other four patterns. The numeric-require synthetic assertion also passed. This count uses a different method from the earlier report; no runtime testing, binary parsing, full source review, or complete security certification implied. Full unit test file added, not yet run as a suite.

## Binary place audit and geometry extraction
- `python tools/review_binary.py place.rbxl` — Linux native liblz4 and libzstd required; reads only class metadata and string properties for scripts; no execution. The audit core was exercised on four nested battle royale places (446 readable scripts). See knowledge/games/nested-archive.md. Native decoders should be run in an isolated environment. No complete binary format support or safety clearance.
- `python tools/extract_geometry.py source.zip "TeamBeacon Blue" clean.rbxmx --member "Old-Open-Source-Levels-master/ROBLOX/Miscellaneous/Crossroads.rbxl"` — reconstructs a named XML Model using fresh Part instances and a small geometry allowlist. Exact source model selection, finite values, bounded sizes, rotation validation, no copied scripts or external references. Refuses existing output file. This is not a general model sanitizer: meshes, rigging, nonprimitive geometry, textures, joints and functionality are omitted. Confirm redistribution rights separately. Three Crossroads outputs passed local structural assertions; missing model rejection passed; Studio import pending.
