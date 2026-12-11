# Generate a Rojo project

From the RobloxForge root:

    python tools/forge_project.py party-roster match-queue objective-set value-label prop-sampler --name MyGame --output MyGame.zip

Extract the ZIP to an empty directory, then run there:

    rojo build default.project.json -o Game.rbxlx

Open Game.rbxlx in Roblox Studio. The generated starter has a baseplate, spawn and the selected ModuleScripts; there is no automatic gameplay. Use the manifest's exact instance paths and the original API contracts. Server modules are placed under ServerScriptService, shared modules under ReplicatedStorage and client modules under StarterPlayerScripts. Roblox clones StarterPlayerScripts into each player's PlayerScripts at runtime. Constructor injection remains explicit. No external packages, third-party content, tests or live services are auto-installed.

The generator reuses the dependency/authority/path validator from Forge Pack. It preserves source subfolders inside each authority root and refuses module/folder collisions or existing ZIP outputs. A deterministic archive includes its license, readme and SHA-256 manifest. Python tests validate the generated tree and ZIP; a real Rojo build and Roblox Studio playtest remain separate checks.

    python -m unittest discover -s tools -p test_forge_project.py
