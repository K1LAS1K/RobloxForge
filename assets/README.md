# Local asset library (starter)
Actual reusable files, not links. First-party assets are original, MIT-licensed, and have no scripts or external dependencies embedded in models/meshes. Studio import/playback has not yet been tested.

- models/*.rbxmx: anchored primitive Models; insert via Studio's Insert from File, or copy instances into a game. Sizes/positions in studs, origin at ground center. Inspect and adjust collision.
- meshes/*.obj: static low-poly meshes, import with Studio 3D Importer, check scale/pivot/normals/collision. OBJ has no rig or texture.
- audio/*.wav: original 16-bit mono PCM, 22050 Hz. Import to the owner's Roblox account/group, then assign the resulting authorized asset ID. Local WAV files are not directly playable by a published Roblox experience.
- animations/prop-keyframes.json: original reusable prop animation data (degrees, studs, seconds), not a published Roblox animation ID or character animation. See player module for sampling/applying to props.
- manifest.json: local paths, usage, license, verification.

Never assume a remotely referenced asset ID is owned by the experience or redistributable. Use local assets where possible. Do not insert models from unknown IDs automatically.

### Historical model extraction
Five actual primitive geometry groups reconstructed from the supplied MIT-licensed Crossroads game are stored in [models/legacy-crossroads/](models/legacy-crossroads/PROVENANCE.md). They contain no scripts or external asset references; import and inspect before use. The ladder is static geometry, not a climbing controller.

## Game-derived assets
[Bulk historical geometry](models/legacy-pack/README.md) contains 62 actual model files. [Game restoration assets](models/game-restorations/README.md) contains reusable source geometry separately from standalone game files (seven actual model files committed). All original script behavior is excluded. Each pack has its own license and manifest; root asset manifest does not enumerate every bulk-pack item.

[Modern primitive map models](models/recovered/README.md): 14 actual files with 27,871 primitive parts, including seven stored Broken PvP map layouts; external MeshParts and original source scripts omitted. Separate manifest and source licenses.

## Ruddev geometry and original media
[133 independent model shards](models/ruddev/README.md) preserve 87,354 source primitive parts from four associated place files, with creator notice and provenance. [Four original WAV sound effects](audio/ORIGINAL-COMBAT.md) and [three original native R6 keyframe sequences](animations/ORIGINAL-R6.md) are stored locally; they are not copied source-game media. Studio import/playback and listening checks pending.

[Effect props](models/effect-props/README.md): three script-free native models with lights and native visual effects. [Gameplay WAVs](audio/gameplay/README.md): three original sound effects. No external asset IDs or Studio test.

[Historical effect library](models/legacy-effects/README.md): 18 source-derived Fire, Smoke, Sparkles, PointLight and SpotLight presets with source settings, license and provenance. No external asset IDs.

[Packt particles](models/packt-particles/README.md) and [original procedural particle textures](textures/procedural-particles/README.md): six native effect configurations and three local PNG files. Original remote media excluded.

[FLIPFALL parts](models/flipfall/README.md) (ten static source-derived props) and [original R6 clips](animations/ORIGINAL-R6.md) (three new authored sequences). Source and original licenses documented separately.

[Original obby audio](audio/obby-kit/README.md): five local PCM WAV cues with source reference provenance.

[Modern native lighting](models/modern-lighting/README.md): 60 atmosphere, lighting and native effect presets with exact source hashes and original/adapted settings.

[Historical Sound settings](sound-presets/legacy/README.md) and [Packt Sound settings](sound-presets/packt/README.md): 73 source-derived reusable presets. Original media references recorded as provenance, not active dependencies.

[Battle Royale UI](ui/packt-battle-royale/README.md): source-derived HUD and spectator layouts, four script-free `.rbxmx` files.

[Coastal Worldgen models](models/coastal-worldgen/README.md): 27 reusable nature, creature, furniture and structure props derived from pinned MIT source formulas.

[Brick Building kit](models/brick-building/README.md): 86 independent source-shaped building pieces and seven palettes.

[Packt Obby native parts](models/packt-obby-parts/README.md): 9 script-free native gameplay geometry presets and layout, actual source metadata preserved.

[Desert Bus models](models/desert-bus/README.md): three exact upstream models, no scripts or remote media.

[Modern Beam and Trail effects](models/modern-beams-trails/README.md): 29 native source-derived profiles; 74 source instances, exact curves and local preview attachments.

[Bangla particles](models/bangla-particles/README.md): 15 disabled reusable ParticleEmitter files with original numeric curves and bounded rates.

[pvp particles](models/pvp-particles/README.md): 55 disabled native source particle presets.

[demon particles](models/demon-particles/README.md): 326 disabled native source particle presets.
