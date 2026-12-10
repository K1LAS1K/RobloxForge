# Preserved historical binary places

Three source-derived original binary place files, separate from the more extensive gameplay rewrites in ../legacy. The pinned MIT source archive is credited to Roblox Corporation (2020); see LICENSE and catalog.json. No full source archive is redistributed.

- Eagles Castle: original hierarchy, models, seats, spawn and geometry preserved. Original has no executable script instances.
- Lost Thoughts Fortress: original hierarchy, models, terrain, spawn and geometry preserved; its one decorative asteroid script is replaced with bounded local effects.
- Pirates Heaven: original hierarchy, models, spawn and geometry preserved; the one original day/night script was read in full and retained unchanged.

All external string media references in the reviewed three source files were cleared. Remote FileMesh instances become unit-scale Brick meshes, retaining their parent geometry, so some visuals differ. Built-in Roblox spawn texture references remain. Original services and other nonmodified chunks are kept unchanged, including old physics/collision and engine configuration. The output is a historical place derivative, not a guarantee of playability on modern Studio. No original script executed; no Studio test performed. See catalog.json for exact hash and change counts.

Open an individual Game.rbxl in Studio only if you want that particular place. Use assets/ for independent reusable models.
