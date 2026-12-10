# Local developer tools

Python 3.10+; standard library only. Run from the clone:

- python tools/search_local.py inventory
- python tools/search_local.py RemoteEvent security
- python tools/verify_offline.py

Search is local text search, not a semantic index or an installer. The verification tool checks actual local bytes against archive-derived Git blob hashes. Neither tool executes Roblox code. Local execution of these scripts in the cloned repo has not yet been performed.

## XML place review
Run `python tools/review_xml.py file.rbxmx` or `python tools/review_xml.py archive.zip --member exact/path.rbxl`. The tool rejects binary places, oversized inputs, Git LFS pointers and DTD/entity declarations; it never extracts a ZIP member to disk. Results are inspection leads, not safe-to-execute decisions. Run tests with `python tools/test_review_xml.py`.

Local smoke check on the uploaded Crossroads XML: 48 script instances (all three script classes counted), 45 distinct instance classes, six scripts with legacy physics signals and no matches for the other four patterns. The numeric-require synthetic assertion also passed. This count uses a different method from the earlier report; no runtime testing, binary parsing, full source review, or complete security certification implied. Full unit test file added, not yet run as a suite.
