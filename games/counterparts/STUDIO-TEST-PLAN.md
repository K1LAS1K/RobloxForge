# Studio acceptance checks

Open each game in isolated local Studio with two clients, inspect Output, test respawn, interactions and cleanup. Check 9 chunks/63 props, four-face wrap, both portal directions/cooldown, die face/result agreement, gravity pause/reset, zone entry/exit and door collision, maze BFS and regeneration, projectile hit and expiry. No live services required. Run `python tools/verify_counterparts.py` first; static checks are not runtime tests.
