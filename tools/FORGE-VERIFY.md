# Verify generated archives

    python tools/forge_verify.py Game.zip

Read-only offline check for Forge Pack, Forge Project and Forge Genre outputs. Verifies every manifest-listed file's exact byte count and SHA-256, rejects missing/extra or duplicate files, unsafe paths, file/directory collisions, symbolic links, encrypted entries, unsupported compression, and oversized archives. The ZIP is never extracted or executed. Limits: 2,048 entries, 64 MiB total declared uncompressed content, 2 MiB manifest. The manifest must be schema 1 and include LICENSE among its payload records.

The manifest is not signed. Someone who changes both the data and its manifest can pass verification. This is an internal consistency check, not proof of origin, rights, trustworthiness, or safe Roblox code. Do not run unfamiliar archives simply because verification succeeds.
