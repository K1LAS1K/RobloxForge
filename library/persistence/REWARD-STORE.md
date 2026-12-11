# Dedicated periodic reward record

Original example, separate from ProfileState schema 1. RewardRecord.new(cap,amount) defines one fixed positive coin grant. inspect(raw) returns a detached validated record or nil/reason. Only a genuinely absent key initializes zero coins; unknown fields and schemas reject. transform(raw,period) returns a new record with both balance and lastPeriod advanced, or nil to cancel. Older/equal periods reject. Revision and balance are bounded.

RewardStore.new(rules,clock,store) accepts original RewardRecord rules, PeriodClock instance and a trusted DataStore-compatible object. claim(key,expectedPeriod,now) verifies trusted server period and calls UpdateAsync on one dedicated key. Callback may run more than once; it must remain non-yielding and free of external side effects. A local per-key in-flight lock and 64-request bound apply per adapter. No blind retries after errors or ambiguous return. A successful service response matching the proposed record returns applied; a lost response returns unknown-outcome, not a guaranteed failure. Subsequent same-period claims cannot advance a valid committed marker again. The caller must reconcile against authoritative storage before showing or spending uncertain balances.

Use one dedicated DataStore namespace and immutable reward configuration per track, derive keys and eligibility from authenticated server state, enforce request budgets and retry policy, and use server UTC seconds. Do not mix this schema with ProfileState, write a cached balance back over it, reset lastPeriod, or use two independent authoritative coin balances. No spending API, cross-key transaction, receipt history, real-money rewards or live DataStore test. Mock tests model callback retry, competing adapter claims and committed-but-lost responses; they are not evidence of Roblox service behavior under outages. Studio/live integration is pending.


## 3.6 cache-bypassing reconciliation

The optional fourth constructor argument is a trusted readFresh(key) callback. In Roblox, create DataStoreGetOptions with UseCache = false and pass it to the dedicated store's GetAsync(key, options). Do not provide a normal cached GetAsync callback. Reference: https://create.roblox.com/docs/cloud-services/data-stores/versioning-listing-and-caching (Caching / Disable caching).

    local options = Instance.new("DataStoreGetOptions")
    options.UseCache = false
    local adapter = RewardStore.new(rules, clock, store, function(key)
        return store:GetAsync(key, options)
    end)

read(key) returns a detached validated stored record with ok, or nil with absent, schema, read-failed, key, busy or reader-unconfigured. It never returns a writable fallback. Reads and claims share one local per-key exclusion and 64-operation budget.

reconcile(key,period) performs one fresh read. period-present means that exact marker was observed; later-period means a later claim was observed, not proof that the requested period was granted. earlier-period or absent is not proof that an ambiguous earlier request cannot still commit. These are observations, not per-request receipts, and do not prove which server granted the reward. Do not automatically refund, grant or overwrite from any reconciliation result. Read errors never become a zero balance. A caller-supplied reader is trusted to actually bypass caching; mock tests cannot validate that service contract. Reconcile only authenticated, server-derived keys and trusted periods, budget calls carefully, and avoid publishing stale balance snapshots. No automatic retry or live DataStore test.
