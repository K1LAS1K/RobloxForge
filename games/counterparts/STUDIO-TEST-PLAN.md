# Studio acceptance checks

Open each game in isolated local Studio with two clients, inspect Output, test respawn, interactions and cleanup. Check 9 chunks/63 props, four-face wrap, both portal directions/cooldown, die face/result agreement, gravity pause/reset, zone entry/exit and door collision, maze BFS and regeneration, projectile hit and expiry. No live services required. Run `python tools/verify_counterparts.py` first; static checks are not runtime tests.

## Pass 02
Test controller button activation and focus on keyboard/controller/touch, skate course checkpoints and boost reset on respawn, toolbar panel switching and health rebind, menu transition reentry, button/proximity doors and platform movement with two clients, card lab private hands and malformed/outdated remote requests, dual tool selection and respawn, liquid fill cap/color/ice/reset. Original VR, Rummy and skate fidelity not claimed.

## Pass 03
Check safety station once-only score and feedback; bridge wave limits and reward contribution; maze connectivity, coin cap and exit; rising water and per-owner temporary platform cap, round cleanup, respawn. Test with two clients. No live services needed.
