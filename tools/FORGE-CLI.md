# RobloxForge quick start

Requires Python 3.10+ and the trusted local RobloxForge checkout. No package installation, network request or Roblox account is required for source export.

Windows: double-click `forge-wizard.cmd` in the repository root, choose an example or genre, then choose a new ZIP file. The launcher uses py -3 or python from PATH; it never installs dependencies or changes execution policy. The same menu works on other platforms using `python forge.py wizard`.

## Unified commands

    python forge.py list
    python forge.py search "capture point"
    python forge.py plan --genre rpg --add save-schedule
    python forge.py build --genre farming --output Farm.zip
    python forge.py build --example control-arena --output Arena.zip
    python forge.py build --modules inventory progression --output Core.zip
    python forge.py verify Arena.zip

The plan command prints the exact source-project manifest without writing anything. Existing output files are never overwritten. Examples keep authored game wiring; genre/module exports contain selected modules but do not automatically connect them to gameplay. Extract to a new empty folder and run `rojo build default.project.json -o Game.rbxlx` with a trusted Rojo installation. Open the result in Studio for local testing. The list command only detects whether a Rojo executable is on PATH; it does not verify or execute it.

Use `python forge.py doctor DIRECTORY` before editing an extracted genre/module starter. It intentionally does not support authored examples or modified projects. Verification is an integrity check, not a source signature or engine validation. The original individual tools remain available and backward compatible.

To create a place file directly from an authored example, install Rojo 7.6.1 and run `python forge.py place --example control-arena --output ControlArena.rbxlx`. See [Forge Place](FORGE-PLACE.md) for scope and limitations.

For an offline source-and-contract reference packet, use `python forge.py context --modules trade-invites --output TradeContext.zip` or `python forge.py context --genre rpg --output RPGContext.zip`. Omit output to inspect the manifest only. See [Forge Context](FORGE-CONTEXT.md); this is not a Rojo starter.

Capture a module baseline with `python forge.py snapshot --output baseline.json`; compare to the current checkout via `python forge.py diff baseline.json --check` or provide a second snapshot. See [Forge Changes](FORGE-CHANGES.md). No automatic migrations or file edits.
