# Harvest Valley

Original MIT farming example for up to eight admitted players, with four fixed beds per private farm (two wheat, two berry). Extra players wait for a free farm. Initial inventory: 12 coins and two seeds of each kind. Wheat grows in eight seconds and yields three units; berry grows in 14 seconds and yields four units. Seed prices are 3/5 coins, produce sales 2/3 coins per unit. Market actions buy one seed or sell up to one harvest batch. Visible signs, growing crops, countdowns and personal HUD show the state.

Build: `python forge.py place --example harvest-valley --output HarvestValley.rbxlx`.

Uses FarmSession, FarmPlot, CropPlot, ResourceLedger and ShopCatalog. All prompt handlers derive actor from Player, validate assignment, alive character, server-observed proximity and shared 0.35-second action limit; plot actions use current server revision and clock. No client-controlled price, quantity, timing or plot owner. Other players cannot plant or harvest someone else's beds; walking on other farms is allowed. Inventory-full harvest leaves crop ready. Disconnect frees the plot, clears visuals and discards in-memory progress. Waiting players can be admitted when a slot opens. No persistence, offline growth, real-money purchases, production movement validation or actual Studio test.

Studio acceptance pending: eight players and waiting ninth, cross-farm access rejection, market and growth, capacity and repeated actions, leave/reassign, death, HUD and prompt layout.
