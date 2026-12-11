# Standalone example export

    python tools/forge_example.py list
    python tools/forge_example.py plan control-arena
    python tools/forge_example.py build control-arena --output ControlArena.zip
    python tools/forge_verify.py ControlArena.zip

Extract into a new folder, then run `rojo build default.project.json -o Game.rbxlx` from that folder. Open the resulting place in Roblox Studio. The original example README and license are included.

Supported examples: framework-starter, grid-world (three local static models), crystal-expedition, control-arena, guard-escape, trade-plaza, checkpoint-rally. All exact source paths are explicitly allowlisted. The exporter rewrites Rojo file paths to included local payloads, preserves instance wiring and enforces server/client/shared placement. It rejects unapproved, duplicate, missing and noncanonical source references, symlinks and unsupported directives. Registered module dependencies are resolved through Forge Pack. No tests, arbitrary archive files, third-party games, or downloads are included. The manifest records file SHA-256 hashes and source provenance; it is not a digital signature.

Unlike Forge Genre, which exports unconnected reusable modules, Forge Example preserves each authored template's existing game scripts. Only original reviewed templates are supported; no general Rojo project importer. Forge Doctor is for generated module starters, not these examples. Rojo builds and Studio behavior must still be tested separately.

Version 4.1 adds `crystal-defense` as the eighth original example.

Version 4.6 adds `harvest-valley` as the ninth original example.
