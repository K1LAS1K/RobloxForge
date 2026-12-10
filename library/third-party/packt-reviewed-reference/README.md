# Reviewed Packt source references
Exact uploaded source bytes (including CRLF and legacy encodings), MIT Packt 2020. Stored as .lua.txt, not executable or automatically loaded. Full source bodies inspected. Do not run these mixed snippets as whole scripts.

- Chapter03/EventAndMethodExamples.lua: Legacy BodyForce, touch callbacks; context-specific.
- Chapter03/FunctionExamples.lua: Random supply, recursion, varargs, endless timer.
- Chapter03/LoopExamples.lua: Anchors all parts, contains endless loop.
- Chapter04/BodyMoverExamples.lua: Deprecated body movers, unlimited forces, original non-UTF8 bytes.

## Eight additional reviewed exact references

- Chapter04/ModuleExamples.lua: Separate ModuleScript/Script fragments, top-level returns; not a standalone module.
- Chapter04/OtherServiceExamples.lua: Mixed UI, input and deprecated collision API; assumes a player variable.
- Chapter04/PlayerServiceExamples.lua: Join/leave, leaderstats, client LocalPlayer, walk speed. Mixed contexts, original CP1252 bytes supplied directly from archive.
- Chapter04/RemoteExamples.lua: Remote/bindable syntax; InvokeClient may stall; camera value is client-controlled.
- Chapter05/Client/ToolHandler.lua: Client-side jump power, stale character and fixed reset; use server-owned replacement.
- Chapter05/Server/Physics.lua: Deprecated collision API and no handling for later accessories.
- Chapter06/Server/GameRunner.lua: Round lifecycle; insufficient spawn handling, stale roster, unbounded waits.
- Chapter06/Server/Loot.lua: Loot model conversion; empty pool, duplicate claims and no server distance validation.

All eight original uploaded hashes verified, including PlayerServiceExamples via direct local archive bytes after a connector encoding mismatch. Twelve references total. None executed.
