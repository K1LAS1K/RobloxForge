# Local developer tools

Python 3.10+; standard library only. Run from the clone:

- python tools/search_local.py inventory
- python tools/search_local.py RemoteEvent security
- python tools/verify_offline.py

Search is local text search, not a semantic index or an installer. The verification tool checks actual local bytes against archive-derived Git blob hashes. Neither tool executes Roblox code. Local execution of these scripts in the cloned repo has not yet been performed.
