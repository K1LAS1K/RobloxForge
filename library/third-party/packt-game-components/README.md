# Packt game components (reference only)
Five actual source files from the owner-supplied archive match Git blobs at upstream commit 7ef4d2e2d9a44807fba4c2fa4017fcaff1899250 exactly. Copyright (c) 2020 Packt, MIT; see LICENSE and manifest.json.
- [Chapter05/Client/Effects.lua](Chapter05/Client/Effects.lua) — Client effects, rotating parts; assumes named folders and valid effect name; no teardown.
- [Chapter06/Client/Display.lua](Chapter06/Client/Display.lua) — Round message and remaining-value GUI binding; assumes the demo hierarchy.
- [Chapter06/Client/Settings.lua](Chapter06/Client/Settings.lua) — Visual settings and example gameplay constants; do not trust client damage/range values.
- [Chapter06/Client/Spectate.lua](Chapter06/Client/Spectate.lua) — Spectator camera and roster; recursive retry and stale character references need replacement.
- [Chapter06/Client/Replication.lua](Chapter06/Client/Replication.lua) — Client cosmetic tracer; unbounded input and assumed remote hierarchy, reference only.
No runtime certification. These modules assume the original demo hierarchy and are not auto-installed. Do not copy the remote handlers or client settings as authoritative game logic. Use the independent examples in library/gameplay-kit for new work. No external assets or monetization code imported.
