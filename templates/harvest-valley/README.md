# Harvest Valley

Original MIT farming example for up to eight admitted players, with four fixed beds per private farm (two wheat, two berry). Extra players wait for a free farm. Initial inventory: 12 coins and two seeds of each kind. Wheat grows in eight seconds and yields three units; berry grows in 14 seconds and yields four units. Seed prices are 3/5 coins, produce sales 2/3 coins per unit. Market actions buy one seed or sell up to one harvest batch. Visible signs, growing crops, countdowns and personal HUD show the state.

Build: `python forge.py place --example harvest-valley --output HarvestValley.rbxlx`.

Uses FarmSession, FarmPlot, CropPlot, ResourceLedger and ShopCatalog. All prompt handlers derive actor from Player, validate assignment, alive character, server-observed proximity and shared 0.35-second action limit; plot actions use current server revision and clock. No client-controlled price, quantity, timing or plot owner. Other players cannot plant or harvest someone else's beds; walking on other farms is allowed. Inventory-full harvest leaves crop ready. Disconnect frees the plot, clears visuals and discards in-memory progress. Waiting players can be admitted when a slot opens. No persistence, offline growth, real-money purchases, production movement validation or actual Studio test.

Studio acceptance pending: eight players and waiting ninth, cross-farm access rejection, market and growth, capacity and repeated actions, leave/reassign, death, HUD and prompt layout.

4.7 adds optional one-time watering per crop. Wheat ripens up to three seconds sooner and berries up to five, consuming one water unit. Start with four water, capacity twelve; visit the shared well to refill your private supply at no cost (five-second successful-refill cooldown). During growth, the plot prompt offers watering only when eligible; after watering it returns to the harvest-ready flow. HUD shows water stock. Server validates ownership, proximity, inventory and current revision. Growth and prompt timing require Studio verification.

4.8 adds three sequential personal quests: harvest two beds (+12 coins), water twice and harvest three beds (+20), then sell twelve produce units (+30). Progress starts after claiming the previous stage, only successful server actions count, and the central quest board grants fixed rewards. Full wallet leaves the quest ready for retry. HUD displays current targets. No durable rewards, reconnect continuity or Studio verification.
