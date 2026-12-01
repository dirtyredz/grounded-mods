---
id: dk-ebd1e2db
type: task
created: 2026-12-01
status: todo
since: 2026-12-01
area: auto-craft
priority: P3
rank: z
parent:
fixes: []
blocked_by: []
relates: []
---
# B2 pooling: durable transaction journal + restart quarantine (deferred)

Deferred from docs/plans/auto-craft-machine-radius-b2.md Chosen scope (owner ruling path: B2 pooled sourcing approved 2026-12-01; mode prototype).

What was cut: a durable, checksummed `AutoCraft.transactions.jsonl` journal (intent before each native mutation, observed result after), durable participant/world identities, detection of incomplete/corrupt/unresolved records on reload BEFORE any automatic drain/craft, cross-restart quarantine of shared participants, deploy.ps1 archival of journals, and the journal/restart/corrupt-record tests.

Why deferred: the Chosen scope instead requires the whole pooled transaction to run inside ONE synchronous game-thread callback so no save or other consumer can capture a half-done state (S2.1 must verify). A process crash mid-transaction is a documented prototype limit (owner informed by Skippy); the only in-session protection is a sticky session fault, with no cross-restart evidence.

Reopen when: S2.1 shows the transaction cannot be confined to one synchronous callback, an item is observed lost or duplicated after a crash/exit or autosave, or B2 moves beyond prototype. Acceptance when built: a crash injected between a donor removal and the matching add is detected on next load before any automatic mutation, evidence preserved, no blind replay.
Related: docs/plans/auto-craft-machine-radius-b2.md, docs/plans/auto-craft-machine-radius.md.
