# Forge Context

    python forge.py context --modules trade-invites --output TradeContext.zip
    python forge.py context --genre rpg --output RPGContext.zip
    python forge.py verify TradeContext.zip

Select original module IDs or one curated genre. Dependency closure and authority checks reuse Forge Pack. The ZIP includes exact original sources, their referenced Markdown contracts once each, LICENSE, context-index.json, CONTEXT-README.md and the normal hash manifest. API evidence includes actual declaration receiver, line and parameter annotations. A missing or ambiguous declared API blocks the export.

This is a read-only coding-agent reference, not a project generator, executable script, prompt service or public API guarantee. Test paths refer to the full repository and specs are not included. Shared contracts may discuss additional modules or link to files not selected. No external content, third-party models, games or arbitrary source paths. The local trusted checkout is the source; checksums are not signatures. Max 2 MiB per payload file, 8 MiB total; output is exclusive and deterministic. No network, automatic code execution or Studio verification. Use Forge Project/Example for runnable-source projects.
