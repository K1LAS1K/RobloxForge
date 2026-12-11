# Persistence primitives

ProfileState is an original pure optimistic-concurrency state machine for server-owned numerical profiles. It is not a complete DataStore wrapper. A read failure or unrecognized schema returns nil; callers must not save defaults in either case. Changes are copied and a save ticket snapshots data and expected revision. A compare-and-swap UpdateAsync callback returns nil on a conflicting revision. Changes during an in-flight save remain dirty. Conflicts freeze writes until an explicit reload/reconciliation policy. Use exactly one outstanding ticket per profile, keep tickets private, and serialize completion. A failed network call can have an ambiguous outcome; do not blindly retry indefinitely or reclassify a conflicting write as success. This version has no session lock, lease, cross-server merging, shutdown scheduling, migration or purchase transaction support.

Integrate through a trusted server adapter with bounded retry/backoff, DataStore request budgets, error reporting, and an isolated test store. The return from UpdateAsync must be checked against the exact ticket record; a callback returning nil is cancellation, not a successful save. No live data requests run in this library. Unit tests authored; Luau execution pending.

See knowledge/security/packt-persistence-review.md and offline Creator Docs for DataStoreService, GlobalDataStore and best practices.

## Save scheduling and migration

[SaveSchedule](SaveSchedule.luau): new(capacity,interval) tracks up to 1,000 trusted profile IDs; add(id,now), take(now,budget) returns detached tickets in earliest-due order (ties by ID), finish(id,token,now,result) accepts saved/clean/deferred/freeze; remove rejects in-flight entries. Use a monotonic server clock and a caller-controlled request budget. At most one outstanding ticket per ID; stale tokens rejected even after remove/re-add. saved/clean/deferred schedule the next interval, freeze removes the entry (caller must quarantine the profile). A deferred result means no ambiguous write occurred. Never classify an unknown network write as deferred. No background loop, live budget calls, automatic retries, timeout recovery, or shutdown flush. The caller must finish every ticket, inspect StoreAdapter results and stop mutation on conflict.

[ProfileMigration](ProfileMigration.luau): convert(record) previews a strictly defined sample legacy schema 0 (flat coins/xp/revision) to ProfileState schema 1 (nested values with stage=1); schema 1 is copied after validation. Returns record and migrated/current, or nil and new/invalid/unsupported. Rejects extra fields rather than silently dropping data. Only a successful read of nil can mean new player. This is not integrated into StoreAdapter: preserving the revision in a preview does not commit the migration. For durable migration, implement a separately reviewed UpdateAsync transaction that compares the original schema/revision and resolves ambiguous results; then load the confirmed current record. Never save preview defaults over existing data.

Both are independent pure modules with CLI specs. No live Roblox persistence tests.

[Dedicated periodic reward record](REWARD-STORE.md): RewardRecord and RewardStore are separate single-key examples, not extensions to ProfileState or production persistence. Mock verification only.
