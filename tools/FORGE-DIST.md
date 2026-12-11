# Download original RobloxForge examples

Open the repository's [Actions runs](https://github.com/K1LAS1K/RobloxForge/actions/workflows/test-luau-library.yml), choose a successful run containing the build-original-examples job, and download the robloxforge-original-examples artifact. GitHub login may be required; artifacts expire after 30 days. This is not a tagged release or live Roblox experience.

The artifact contains seven .rbxlx files and their matching editable source ZIPs, LICENSE, README.txt, distribution.json and SHA256SUMS. Open a place in Studio and test locally. No game was published. Do not mistake successful Rojo serialization for runtime multiplayer validation.

To reproduce locally using a trusted installed Rojo 7.6.1:

    python tools/forge_dist.py build --output dist
    python tools/forge_dist.py verify dist

The output directory must not exist. All builds finish in temporary storage before output creation. An I/O failure during final copy may leave a partial output directory; it is never automatically removed. The verifier checks exact file inventory, hashes and nested source ZIP manifests. Checksums are not signatures. No third-party imports are packaged.

2.0 artifact verified available: [robloxforge-original-examples](https://github.com/K1LAS1K/RobloxForge/actions/runs/48701435480/artifacts/16482107171). 2.1 adds separate Windows and macOS build checks with pinned Rojo archives. The download remains the Linux-built distribution; Studio behavior is not tested by these builds.

2.5 adds Guard Escape as the fifth example; older artifacts contain four examples. The current verifier expects the current allowlist.

2.9 adds Trade Plaza as the sixth example; earlier distributions contain fewer examples.

3.8 adds Checkpoint Rally as the seventh example.

Version 4.1 adds `crystal-defense` as the eighth original example.

Version 4.6 adds `harvest-valley` as the ninth original example.
