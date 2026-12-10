# Archive media inventory and import boundary

Recomputed SHA-256 of all seven supplied ZIPs; each matches knowledge/source-hashes.json. Re-inspected archive entries and checked the first bytes of every Creator Docs file with common media/model extensions. The 2,269 English Markdown/YAML files are genuine UTF-8, not LFS pointers. The separately scoped global archive counts in sources.json include other paths.

In the Creator Docs archive, every inspected entry of the following extensions is a Git LFS pointer, not the actual asset:

| Extension | Count |
|---|---:|
| PNG | 4319 |
| JPG | 1376 |
| JPEG | 99 |
| WebP | 212 |
| MP4 | 810 |
| ZIP | 73 |
| FBX | 34 |
| WAV | 31 |
| MP3 | 19 |
| Blend | 17 |
| OGG | 10 |
| RBXL | 9 |
| RBXM | 8 |
| RBXLX | 1 |
| OBJ | 1 |

Do not upload these pointers as playable sounds, models, animation files or textures. The documentation license does not establish all underlying asset rights. The actual binary bytes and redistribution rights must be obtained and checked before importing.

The bulk text importer was tested against the exact snapshot, including idempotence via a second dry run. It preserves original text and license notices; it does not certify every code example as safe to execute. Seven animation/audio API files were additionally vendored by matching Git blob identifiers. No new source game models were extracted this pass. Prior place inspection and security limitations remain.
