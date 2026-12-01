## Chosen scope (lead, 2026-12-01; weighs the plan-trimmer's cut list, .tmp/b2-trim.md)

Owner rows 1-4 kept whole (row 4: "I want ingredients pooled across nearby chests (B2), not single-chest."). S1 unchanged and still runs first (with the keybinds relaunch); B2 starts only after S1's recorded Go. Item conservation is never relaxed: reachable loss/duplication = blocker, "pause and log" is not success.
- **KEEP, S2.1 as ONE focused live experiment before any infrastructure** (existing harness, one-shot mode, disposable world copy, real multi-unit recipe split over 2-3 chests): fully-removed and partial stack merge behaviour; injected abort AFTER native removal and BEFORE the matching add with the production transfer helper restoring the OBSERVED quantity; uninterrupted consolidation + exactly one native craft with exact debits/one queue entry/unchanged player and unrelated contents/distant completion; capacity-refusal changes nothing. Go/No-go recorded in `.tmp/station-radius-b2-safety-report.md`; missing evidence = inconclusive = no B2.
- **KEEP:** consolidation design (move only deficits to one capacity-feasible primary, then one native call); strict inventory/queue reads (no skipped null/failed pointers, no truncated traversal reported as success); joint-capacity preflight before the first removal; in-memory record of OBSERVED debits/credits, "add only the observed removed amount", verify paired deltas, reverse using observed counts on a proven unchanged refusal, never refund after observed success; post-call guard (per-chest D(c,r), unrelated rows, queue +1 with right output, station and player inventories unchanged); one session-wide exclusion + sticky integrity fault that survives Rebuild/AUTO toggles; never stage in the station inventory; exact output deltas on finished-item takes; serial fresh counts; limiter uses the same pooled snapshot when it exists.
- **REQUIRED DESIGN CONSTRAINT replacing the journal:** the whole transaction (pre-read, removals, adds, native call, guard, rollback) runs inside ONE synchronous game-thread callback so no save or other game-thread consumer can capture a half-done state; S2.1 must verify this holds (the callback chain does not yield) or report the gap. A mid-transaction process crash is accepted as a documented prototype limit (owner told), not silently ignored.
- **CUT / DEFERRED to Docket (reopen on an observed failure):** durable checksummed `AutoCraft.transactions.jsonl` journal + durable participant/world identities + cross-restart quarantine + deploy archival + journal tests; `InventoryAccess` extraction (strict reads added in place); generic `PooledCraftTransaction` policy/port framework (keep small allocation/delta helpers with production-path tests); separate `PooledCraftExperiment` subsystem (one-shot mode in the existing harness) and separate `reflection_check/PooledCraftChecks.cpp` (extend the existing observer to all participants); universal original-slot restoration and a general layout simulator (keep per-chest counts, item metadata, joint capacity for the supported items; unsupported cases refuse before mutation) — UNLESS S2.1 shows slot placement is semantically significant, then it is back in; new SEH recovery layer (existing guards + explicit post-mutation verification).
- **Estimates (agent time, not engineering days):** S2.1 experiment: harness mode + build ~2-3 h, one relaunch session on a world copy ~1 h incl. the owner/validator observations, Go/No-go report same day. After Go: B2 executor + tests + route integration ~4-6 h build, one staged relaunch and the independent validator compare PASS ~2-3 h. Total ~1.5 working days if S2.1 is Go; if S2.1 is No-go B2 stops there (no weaker fallback).
- **Validation:** parent bar stands (S1 independent read-only observations; one validator compare PASS at S2 on the staged build, baseline = its own observation of no distant batch on the accepted keybinds build). Changed acceptance: pooled split-ingredient craft with exact per-chest debits, injected-abort rollback proven (independent before/after of donor/primary counts, metadata, queue, player), capacity refusal changes nothing, no staging in station inventory; restart/journal legs CUT with the journal. Re-run of the validation-bar check on the amended acceptance: pending.

## Owner asks (verbatim)

| # | Owner's words (verbatim, with source) | Slice | Real-data acceptance check | Status |
|---|---|---|---|---|
| 1 | "lets explore the ability for a machine to see chest within its range first" - BRIEF, owner ask | S1–S3 | In a copy of the owner's world, enumerate actual storage around a station, then consume one complete batch through its real production queue. | kept |
| 2 | "where its deciding to find those material numbers? is it whats visible to that machine?" - BRIEF, earlier owner question | S2–S3 | Compare B2 membership, pooled quantities and implemented limiter counts against independently observed real chests; exclude player inventory and out-of-range storage. | kept |
| 3 | "did we ever check if the machine still works when im not near it?" - BRIEF, earlier owner question | S1, S3 | Keep the host more than 50 m away; observe exact consumption, one correct queue entry and completion after production time + 2 seconds. | kept |
| 4 | "I want ingredients pooled across nearby chests (B2), not single-chest." - BRIEF, new Owner ask | S2, S3 | Split a real recipe's required units across 2–3 eligible chests so no chest contains a complete batch; require successful timed production, exact donor debits and proven rollback on an injected failure. | kept |

No owner ask is narrowed. **B2 enablement is blocked until conservation prerequisites below are proven.** A paused station or detected loss is not a successful conservation result.

## Goal

Replace S2 with host-only pooled sourcing: aggregate each ingredient across eligible chests within station radius R, consolidate only missing units into one primary chest, then invoke `exe+0x1785940` for normal timed production. Preserve item quantities and metadata through successful crafting or exact rollback.

This amendment belongs at `G/docs/plans/auto-craft-machine-radius-b2.md`, where `G = ~/projects/Grounded`. It supersedes B1-specific S2 requirements and associated acceptance checks. **S1 is unchanged**, including its standalone delivery and recorded Go prerequisite. Retain the parent's global-only Chosen scope and Validation amendment; no per-station source UI or route fields.

Diagnosis: none (new sourcing feature; inspecting transaction prerequisites is necessary to shape its implementation, not a reported-bug diagnosis).

## Placement

Source paths are relative to the implementation branch based on accepted keybinds S3.

| File | Responsibility and placement |
|---|---|
| `G/docs/plans/auto-craft-machine-radius-b2.md` | This amendment and its gate/evidence links. |
| `src/autocraft/sourcing/StationChestCache.{hpp,cpp}` | Reuse the S1 discovery work for complete storage generations, identity checks and station-relative eligibility. |
| `src/autocraft/sourcing/StationSourceCraft.{hpp,cpp}` | Reuse S1's guarded native binding. Keep the single-container call separate from pooling. |
| New `src/autocraft/inventory/InventoryAccess.{hpp,cpp}` | Extract inventory reading, item/row types and create/add/remove/capacity wrappers from `AutoCraftWorld`; add strict slot-aware snapshots and proven restoration access here. |
| `src/autocraft/AutoCraftWorld.{hpp,cpp}` | Retain actor, recipe and world access; delegate inventory binding/access to the extraction. Preserve existing public call compatibility. |
| New `src/autocraft/rules/PooledCraftTransaction.{hpp,cpp}` | Pure donor allocation, transaction states, expected deltas and rollback decisions. Production and fault-injection tests execute this same policy. |
| New `src/autocraft/sourcing/PooledCraft.{hpp,cpp}` | Game-thread execution of the transaction policy; own exclusion, snapshot refresh and native-operation sequencing. |
| New `src/autocraft/sourcing/TransactionJournal.{hpp,cpp}` | Checked durable intent records, evidence serialization and unresolved-transaction quarantine. Independent of station-setting serialization. |
| `src/autocraft/ProductionQueue.{hpp,cpp}` | Strict queue snapshots: distinguish failed reads from null entries and preserve existing-entry identities and quantities. |
| `src/autocraft/AutoCraftLoop.cpp` | Route dispatch at both timed firing sites, serial fresh reads, output handling and integrity-fault preservation across `Rebuild`. |
| `src/autocraft/rules/AutoCraftRules.{hpp,cpp}` | Global route/radius parsing and checked shared aggregation; extract aggregation into a responsibility-named rules file if its interface becomes substantial. |
| `src/autocraft/AutoCraft.cpp` | Journal initialization before any B2 entry point; startup route/radius diagnostics. |
| New `src/autocraft/experiments/PooledCraftExperiment.{hpp,cpp}`; change `AutoCraftExperiments.cpp` | Separate B2 proof/fault-injection mode, dispatched through the existing harness. Do not alter S1's experiment behavior. |
| New `tools/autocraft_check/PooledCraftChecks.{hpp,cpp}`; change `tools/autocraft_check.cpp` | Transaction/fault-injection checks registered in the existing fast-gate executable. |
| New `tools/reflection_check/PooledCraftChecks.cpp`; change `Checks.hpp`, `main.cpp` | Read-only capture of actual participants, slots, quantities and queue state for independent validation. |
| `CMakeLists.txt` | Register extracted sources in DLL and reflection targets; link pure transaction policy into `autocraft_check`. |
| `scripts/deploy.ps1` | Preserve and archive transaction journals; never silently purge unresolved evidence. |
| Limiter `InventoryCounts.{hpp,cpp}`, **if present on the accepted base** | Consume the actual B2 snapshot; do not create a second source-discovery/counting path. |

Inventory extraction callers are loop capacity/drain/craft functions, experiment inventory/capacity/move/craft functions, `ProductionQueue`, and reflection-check inventory inspection. Preserve Add/Remove probe-hook binding behavior. Preserve `FindActorsOfClasses`' exact-class contract used by loop resolution, `ChestAssign` and reflection checks.

Current loop/World/test files are approximately 502/635/412 lines. Keep every resulting code file below approximately 800 lines.

**Candidate choice**

| Candidate | Evidence and failure modes | Decision |
|---|---|---|
| **CONSOLIDATE** | Reuses an existing eligible chest and S1's timed native. Moves only deficits. Risks: partial remove/add, stack merging, insufficient joint capacity, failed restoration, callback interference and craft consumption without enqueue. | **Selected, conditional on the safety gate.** Smallest added inventory lifecycle. |
| **STAGE** | A separate staging inventory requires creation, ownership, GC/lifetime, capacity, persistence and recovery contracts absent from the source. Still requires donor rollback and native-craft recovery. Station inventory is prohibited. | Reject for this slice; more unproven machinery without eliminating transfer risk. |
| **Own remove-from-many + queue add** | Spike identifies queue insertion at `0x17801b0`, but source exposes no verified enqueue transaction or inverse cancellation. Requires reproducing timer/recipe/output ownership behavior. | Reject; largest native correctness surface. |

The supplied evidence does **not** establish a currently usable loss-free implementation:

- `AutoCraftWorld.cpp:234` can report readable inventory despite skipped failed pointer reads or truncated traversal; `ItemStack` has no slot or restoration metadata.
- `AddItem` reports absence of an exception, not accepted quantity; `RemoveItem` can fault after mutation.
- `.tmp/autocraft-m1-handoff.md` leaves whole-stack capacity and merge/lifetime behavior open.
- `AutoCraftLoop.cpp:245` uses best-effort recreation for rollback and explicitly logs possible item loss. The spike's suggestion that this pattern covers pooling is therefore too strong.
- `GameThread.cpp:61` suppresses recursive mod listeners but still calls original `ProcessEvent`; it is not an engine transaction lock.

Tradeoff: CONSOLIDATE avoids a new container and custom production queue, but requires a real inverse for inventory mutations. A journal and post-call checks cannot replace that inverse.

## Sequence

### S2.1 — essential — Close the native safety gate  
**Size L; estimate 1–2 engineering days for investigation and proof, potentially a blocker.**

After S1 Go, use a separate B2 experiment on a disposable owner-world copy. Establish:

1. Complete readable inventories, physical slots, stack limits, merge rules and all metadata necessary to restore consumed stacks.
2. Native restoration to the **original chest and original slot**, including a fully consumed stack and a partially consumed stack. Generic row/count `CreateItem` plus `AddItem` is insufficient evidence.
3. Joint primary capacity for the complete consolidation plan, including competing ingredient rows and installed stack-size modifications.
4. The failure behavior of every remove/add/craft operation, including partial mutation and inverse-operation failure.
5. Isolation from other consumers and saves during the mutation window. A synchronous call and a mod busy flag alone do not prove this.
6. The native craft's possible outcomes, especially consumption without enqueue or output left in station inventory.
7. A real supported recipe requiring more than one unit. Do not modify recipe data to manufacture pooled acceptance.

Record native contracts, executable identity and independent observations in `G/.tmp/station-radius-b2-safety-report.md`.

**Go requires a demonstrated restoration mechanism and an isolation contract that exclude reachable unrecoverable loss/duplication.** If rollback itself can fail without a proven conservation-preserving resolution, stop B2 enablement. Do not substitute B1, best-effort compensation or “pause and log” as completion.

### S2.2 — essential — Extract strict access and build the pure plan  
**Size M; estimate 1 day.**

Extract inventory access before adding transaction responsibilities. Maintain existing caller compatibility; strict snapshot failures must never become empty inventories.

A strict snapshot includes container identity, readable slot layout, every occupied slot's item identity/metadata/count, empty slots, capacity/stack limits, station queue, station inventory and player inventory. Reject invalid lengths, failed reads, unknown item data, duplicate ownership and arithmetic overflow.

Reuse checked aggregation for repeated recipe requirements. Match full row identity, including table identity; persist names/paths rather than process-local FName indices.

Publish only complete chest-discovery generations. Revalidate current identities and distance `<= R`; deduplicate inventories and exclude players, production buildings and ground items. Choose scan scheduling from S1 measurements.

For each primary candidate, in deterministic distance/identity order:

- Allocate its existing units first.
- Allocate only each ingredient's deficit from other eligible chests, then slots, in deterministic order.
- Calculate the entire resulting primary layout before any removal.
- Choose the first plan that fits; a chest already holding a complete batch produces a zero-transfer plan.
- If pooled quantities suffice but no primary can safely hold the consolidated batch, wait with a capacity reason and change nothing.

No speculative limiter interface is required when the limiter is absent.

### S2.3 — essential — Establish durable intent and exclusion  
**Size M; estimate 1 day.**

Use a dedicated versioned `AutoCraft.transactions.jsonl` journal beside existing sidecars. Do not add route fields or transaction data to `AutoCraft.stations.json`.

Before the first mutation, durably record:

- Transaction ID, game/build identity, world/save identity when provable.
- Station and every participant's durable identity plus diagnostic class/location.
- Recipe, eligible membership, full before-images, donor-slot debits and destination placement.
- Expected queue/output change and inverse operations.

Write checked, length-delimited/checksummed records with checked durable flushes. Persist operation intent **before** each native mutation and its observed result afterward. Terminal states distinguish committed, completely rolled back and unresolved. `ALog` remains a readable summary, not the journal: its current bounded buffer and unchecked I/O are unsuitable.

Use one nonblocking transaction guard across B2 loop and experiment entry points. Nested requests defer without mutation. Prevent participating drain/craft paths and station-state replacement from running inside the transaction. Handle C++ exceptions and SEH explicitly; do not assume ordinary RAII always runs after SEH.

The gate must separately establish that native callbacks cannot mutate participants or serialize an intermediate state. If that cannot be established with existing contracts, report the missing interception/native primitive; do not claim the busy flag solves it.

### S2.4 — essential — Execute consolidation and exact rollback  
**Size L; estimate 1–2 days after the safety gate.**

Use this order:

1. Resolve any prior integrity quarantine before draining or crafting.
2. Finish permitted assigned-output handling; then take the fresh transaction snapshot.
3. Check authority, positive production time, queue admission, output capacity, pooled requirements, limits and restoration prerequisites.
4. Acquire exclusion, refresh/revalidate the complete snapshot, reserve necessary capacity/restoration resources and persist prepared intent.
5. For each transfer, remove the planned amount from its donor slot. Read back immediately; native return values are supplementary evidence.
6. Add **only the observed removed amount** to the primary using the proven item-preserving mechanism. Read back both inventories and all affected slots.
7. Require exact paired deltas before advancing. Recheck the consolidated primary and queue immediately before calling `0x1785940` once.
8. Verify the full post-call guard, then persist the terminal result before permitting another transaction.

Never add first. Never dereference a removed item pointer without fresh liveness/ownership verification. Never stage ingredients in the station inventory, even temporarily between mod calls.

**Rollback rules**

| Observed state | Required response |
|---|---|
| Failure before any mutation | Abort; no compensation. |
| Donor lost `d`, primary gained `a`, with all effects readable and `0 <= a <= d` | Restore the uncredited `d-a` units to their original donor slots using the proven inverse. Reverse the credited `a` transfer, then prior completed transfers in reverse order. |
| Craft declined with no craft-side mutation | Reverse all consolidation transfers. |
| Craft consumed ingredients but created no output anywhere and did not change the queue, all independently readable under isolation | Restore the exact consumed primary-slot state to the pre-call consolidated image, then reverse consolidation to the original donor slots. This recovery must be proven in S2.1. |
| Exact successful craft observed despite a fault return | Do not refund. Record observed commitment and sticky fault; prevent another batch pending inspection. |
| Output exists without the expected queue entry, wrong queue/output, unreadable state or unexplained mutation | Do not blindly refund or delete output. Quarantine immediately. A verified output/queue inverse is required to recover; without it this is a B2 enablement blocker. |
| Inverse fails, participant disappears, slot cannot be restored or ownership is ambiguous | Preserve evidence and quarantine participants. No retry, alternate-chest refund or invented replacement. This is an unrecoverable case and fails conservation acceptance. |

A successful rollback restores the original chest, slot, metadata and count of every affected stack; unrelated slots and the queue remain unchanged. Merely restoring pooled totals is insufficient.

### S2.5 — essential — Apply the post-call guard and recovery policy  
**Size M; estimate 0.5–1 day.**

For ingredient row `r`, let `D(c,r)` be the planned contribution from chest `c`, and `Req(r)` the aggregated recipe requirement. Success requires:

- Each chest's observed decrease equals its own `D(c,r)`.
- The sum of those contributions equals `Req(r)`.
- Every unrelated row/slot is unchanged.
- Queue entry count increases by exactly one; the new entry has the correct output row and quantity; existing entries remain intact.
- Station inventory returns to its pre-call state.
- Player inventory remains unchanged.
- No unexplained owned or loose transfer item remains.

Do **not** require each donor to lose the entire recipe quantity. Check both individual allocation and pooled conservation.

Any unreadability, native fault or mismatch sets a sticky integrity fault and records complete before/after evidence, native status, operation sequence and rollback results. A total-only comparison is insufficient.

Store faults outside the rebuilt station vector. Preserve them across link edits, rescans, world changes and restart. Quarantine other stations sharing unresolved participants; if participant identity is uncertain, stop all automatic mutation until reconciled.

On reload, detect incomplete, corrupt or unresolved journal records **before any automatic drain/craft**. Do not replay additions automatically: journal durability is not atomic with game saves, and class/location matching is not a durable identity. Even a committed journal record does not prove which save generation was loaded.

This prototype chooses **detection and explicit reconciliation**, not automatic cross-load item repair. A fully verified rollback may subsequently be reset explicitly; toggling AUTO or restarting must never erase unresolved evidence.

### S2.6 — essential — Integrate global routing, draining and limiter semantics  
**Size M; estimate 0.5–1 day.**

Add global `route: "stationRadius"` and finite positive `stationRadius`, default **2000 cm**. Keep `vanilla` the default and its player-distance behavior intact. Configuration remains startup-loaded; changing route/radius requires restart. No per-station source control, route override or settings-schema bump.

Update `ConfigProblem`, `ResolveDue` and both timed firing branches in `TickStation`. Keep named-source requirements specific to legacy `containerCraft`.

Evaluate stations serially. Every station obtains fresh quantities after previous stations and drains finish. Never share quantity snapshots across station transactions.

The assigned output chest may also be an eligible input chest; count it once. Keep conservative whole-output-batch capacity admission. Without an output chest, retain bounded queue filling and manual collection.

For B2:

- Never send unexpected station-inventory contents through legacy `DrainOutput` compensation. The existing drain treats all such contents as output.
- Require readable queue/destination snapshots and **exact** output deltas around native finished-item takes; existing `>=` checks are insufficient.
- Any residual native-craft output or uncertain take faults before further automatic work.

Limiter input totals are the pooled quantities from the **same snapshot** used for allocation and batch admission. Apply reserve arithmetic to each aggregated requirement after one batch. Preserve output-cap scope: assigned destination plus committed machine output, deduplicated. If the limiter remains absent, amend its plan without adding controls or a speculative interface.

### S2.7 — essential — Fast gate, consolidated acceptance and documentation  
**Size M; estimate 0.5–1 day plus owner session.**

Run verification, freeze the implementation SHA and artifact hashes, then complete the independent validation sequence below. Keep S1 evidence separate from proof of repeated B2 AUTO production. No push.

**Build ETA:** approximately **6–9 engineering days**, conditional on S2.1 closing with the existing/native inventory model. First go/no-go report: **1–2 days**. Failure to prove restoration, isolation or queue-failure recovery invalidates that delivery estimate; it does not authorize weaker conservation.

## Tests

Register focused checks in `autocraft_check`; use the production transaction policy with a deterministic fake inventory/native port.

- Combined-only sufficiency across 2–3 chests; insufficient total; duplicate requirements/inventories; deterministic allocation; zero-transfer primary.
- Exact radius boundary, moved/stale chests, incomplete discovery and unreadable slots.
- Joint capacity across rows, partial stack space, full chests, primary selection and metadata-preserving stack splits.
- Overflow and row-table identity collisions.
- Every transaction boundary: failure before/after remove, partial remove, before/after add, partial add, fault after mutation, failed read and journal-write failure.
- Reverse-order rollback restores exact chest/slot/metadata state; rollback-operation failure cannot report success.
- Craft decline, consumption without enqueue, residual output, wrong output quantity, queue duplication, unrelated mutation and player-inventory mutation.
- Reentrant transaction/drain/experiment requests; two stations sharing chests see serial fresh counts.
- Torn/corrupt journals, incomplete intent, loaded-save mismatch, ambiguous endpoint identity and no blind replay.
- Integrity fault survives unrelated edits, rescan, AUTO toggles and restart.
- Same-snapshot limiter admission when implemented.
- Existing configuration, queue, chest-assignment and keybinding checks remain passing.

Include a deterministic diagnostic failure after a donor removal and before its matching add, using real native mutations followed by the production rollback path. Injection belongs to the B2 experiment, disabled during normal AUTO.

Pure tests establish policy behavior, not native atomicity. A passing fake rollback cannot close S2.1.

## Verification

The implementer must run from the implementation worktree:

- `powershell -File scripts\build.ps1` — required fast gate, with executable signature checking enabled.
- `out\reflection_check.exe` — staged live read-only inspection; `SKIPPED` is not a pass.

The build script runs `aobcheck` and `autocraft_check`. Every new native binding must have an image-derived unique signature and explicit availability checks.

The orchestrator stages the matching DLL and Controls companion trio with Grounded closed; the validator does not install. Preserve journals and world copies during deployment.

Confirm both supported machines, successive distant batches, shared-source stations, output-capacity stop/resume, no-output-chest operation, global-route restart persistence and vanilla regression behavior. Require exact rollback before restoring normal AUTO after fault injection.

## Validation

- **Claim:** B2 produces timed batches from ingredients split across eligible nearby chests, including while the host is distant, with exact source consumption and exact rollback of an interrupted consolidation.
- **Metric:** Deterministic PASS/FAIL; ingredient/output discrepancy **0 units**; unrelated/player changes **0 units**; queue change **exactly +1 correct entry** on success; rollback differences **0 slots, metadata fields or units**.
- **Method:** Independent `validator` follows `~/.claude/agents/validator.md`, using staged packaged builds on host7 and disposable copies of the owner's real world. Record both full SHAs, DLL/companion hashes, game build, actual recipe requirements, chest positions/slots, configuration and journal artifacts. Producer logs supplement independent observations only.

  1. Preserve the parent's baseline: accepted pre-radius build, real nearby ingredients, AUTO enabled, host beyond 50 m and `2R`; independently observe no distant batch. Baseline-before-developer ordering remains cut by the parent's Validation amendment.
  2. Confirm S1's independently supported Go report without changing its experiment.
  3. Select a real supported recipe requiring more than one unit. Split one batch across 2–3 in-range chests so no individual chest suffices. Record the donor allocation independently. If no such recipe exists, report this acceptance leg **INCONCLUSIVE**; do not alter recipe data or silently waive it.
  4. On B2, require exact per-chest debits, pooled debit equal to requirements, unchanged unrelated/player contents and one correct queue entry. Remain beyond 50 m and `2R`; observe completion after production time + 2 seconds. Exercise successive batches and both supported station types.
  5. Exercise out-of-range exclusion, moved-chest refresh, overlapping station pools, joint primary-capacity refusal, full output destination and no-output-chest queue bounds. Blocked cases consume nothing.
  6. With AUTO disabled for competing consumers, run the one-shot injected failure after the first donor removal and before crediting the primary. Independently compare original and restored donor/primary slots, metadata and quantities; require unchanged queue/player inventory. If the boundary cannot be injected, rollback is unproven and the verdict cannot be PASS.
  7. Exercise interrupted-journal restart on the disposable environment: require detection before automatic mutation, preserved evidence and no duplicate refund. A journal/save mismatch must quarantine rather than replay.
  8. Verify fault persistence across unrelated station edits and restart. Switch global route back to vanilla and restart: distant firing stops, nearby behavior resumes. If limiter implementation exists, verify its pooled totals and reserve stop/resume against the same actual chest set.

- **Runs:** One deterministic consolidated sequence per SHA; record unavailable baseline feature legs explicitly.
- **Target:** One independent compare **PASS** with every applicable checkpoint satisfied. Any reachable loss/duplication is **FAIL**; missing native, rollback, recipe or independent-observation evidence is **INCONCLUSIVE**, never acceptance.
- **Baseline:** pending. Orchestrator records the validator's pre-change SHA, observations and report.

## Docs

- `G/docs/plans/auto-craft-machine-radius.md`: link this amendment; retain S1 unchanged and supersede B1-only S2/acceptance statements.
- `G/docs/plans/auto-craft-limiter.md`: replace individual-chest sufficiency with pooled batch admission using the same snapshot.
- `G/docs/DECISIONS.md`: conditional CONSOLIDATE selection, rejected alternatives, global-only configuration and conservation gate.
- `G/docs/GOTCHAS.md`: station drain trap; call success versus quantity success; slot rollback; reentrancy limits; journal/save mismatch and quarantine.
- `G/docs/FEATURES.md`: distinguish planned, gated and independently validated B2 behavior.
- `G/STRUCTURE.md`: list the amendment under existing plans layout bullets.
- Native `README.md`: route/radius units, restart requirement, capacity waits, integrity recovery procedure and journal preservation.

Flag existing discrepancies: root architecture still describes own mods as pak-only; parent S2's per-station controls and fixed 30-second refresh are superseded by Chosen scope. Avoid unrelated documentation cleanup.

## Open questions / assumptions

- **Safety remains unresolved:** current source proves neither exact-slot restoration nor isolation nor recovery from every native-craft failure. The implementation must close these gates before enabling B2.
- **Crash handling:** detection and quarantine satisfy the requested minimum for crash evidence; they do not excuse a reachable in-session loss/duplication path.
- **Capacity:** wait without mutation when no eligible primary can safely hold consolidation. Do not evict unrelated items, use station inventory or fall back to player sourcing.
- **Real recipe:** existence of a supported multi-unit recipe remains to be verified. Missing evidence blocks pooled acceptance rather than narrowing row 4.
- **Base:** re-read accepted keybinds S3 and any subsequently landed limiter/S1 implementation before coding.
- **Delivery:** this read-only session produced amendment text only. No file was written, code changed, build/test executed or live result claimed.
## Validation-bar check result for the B2 Chosen scope (Sol/high, 2026-12-01; .tmp/b2-bar-check.md) — BAR OK
- **Baseline:** retain the parent's independent observation (distant real AUTO station, complete nearby ingredients, host 50+ m away, no batch) on the accepted keybinds build; before-dispatch ordering stays cut.
- **S2.1 evidence (all independent, producer-only = INCONCLUSIVE):** experiment SHA/build identity + disposable world copy + real multi-unit recipe split across 2-3 chests; fully-removed stack and partial-stack merge captures (quantities + metadata); a trace that pre-read, transfer, native craft, guard and rollback run in ONE synchronous game-thread callback without yielding; injected abort after observed native removal and before the matching add (production helper restores only the observed quantity); before/after donor, primary, queue, player, station and unrelated captures with zero discrepancy; uninterrupted consolidation (exact donor debits, no station staging, exactly one native craft/queue entry, distant completion); joint-capacity refusal changes nothing; Go/No-go recorded in `.tmp/station-radius-b2-safety-report.md`.
- **S2 compare PASS legs (10):** name baseline + after SHAs; S1 Go replay on the candidate; real split recipe with exact per-chest and pooled debits; unchanged player/station/unrelated, one queue entry, distant completion, successive batches, both machines; out-of-range exclusion, moved-chest refresh, overlapping-pool serial counts; capacity/full-output refusals consume nothing, no-output bounded; incorporate candidate-valid S2.1 abort evidence; sticky fault survives Rebuild/AUTO toggles/unrelated edits within the session; vanilla route + config restart persistence + chest/keybind/stock regressions; limiter pooled totals if present.
- **Cut from the Validation section:** journal artifacts, interrupted-journal restart/quarantine/no-duplicate-refund, cross-restart fault persistence (same-session kept), universal original-slot equality (unless S2.1 shows placement matters), durable identity/corruption/replay/deploy archival/crash recovery legs. Ordinary config-route restart persistence stays.
- **Mid-transaction process crash:** accepted documented prototype limit (dk-ebd1e2db), not a PASS leg or a recovery claim; reachable loss/duplication without a crash still blocks.
- **Validator brief:** both plan paths (b2 controls scope, parent supplies the Validation amendment), full S1-Go SHA, accepted-keybinds baseline SHA, S2.1 SHA if distinct, reviewed staged-B2 SHA, literal wildcard-free capture manifest (S2.1 report, callback trace, merge/removal obs, abort before/after, consolidation + far timer, capacity refusal, baseline queue, S1 replay, split-recipe both-machine runs, range/move/overlap, capacity/no-output, session-fault persistence, vanilla/config-restart regressions, hashes/configs/logs/screens/videos).
