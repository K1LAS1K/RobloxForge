# Genre-based starter selection

Thirteen original curated selections follow the [genre cookbook](../knowledge/game-development.md). They select actual registered modules, not complete games or verified engine integrations.

    python tools/forge_genre.py list
    python tools/forge_genre.py plan rpg
    python tools/forge_genre.py build farming --name FarmGame --add party-roster --output FarmGame.zip

Extract the ZIP into a new folder, run `rojo build default.project.json -o Game.rbxlx` there and open the result in Studio. The project contains a baseplate/spawn and the selected ModuleScripts, with private server code separated from client/shared code. Implement your own gameplay composition; there is no automatic module activation, networking, or third-party content.

All preset IDs and module selections are validated. Dependencies, source paths and authority boundaries are checked by Forge Pack; Forge Project generates the actual source ZIP. Add modules using repeated --add flags. Existing ZIPs are not overwritten. CI fixture tests exercise all 13 presets against the live registry; the tests are not a Rojo build or Studio playtest.
