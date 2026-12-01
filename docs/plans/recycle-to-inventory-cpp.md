## Chosen scope (lead, 2026-11-30, after plan-trimmer)

### Amendment 2026-11-30 (lead, told Skippy)

Owner loosened constraints: C++ only, parallel angles (toolchain, RE, prior-art, grant design), prototype-sized, time-boxed by owner to a ~2 h target. The UE4SS C++ template is blocked by the private UEPseudo repo (needs an Epic-linked GitHub), so the toolchain is a standalone MinHook DLL plus signature scan, no UE4SS SDK, loaded via a UE4SS Lua `package.loadlib` stub (unverified) or a proxy DLL. S1 and S2 are collapsed into one DLL that logs and grants.

Mode: prototype. Build slices S1 -> S2 -> S3 in order; S1 is a stop/report gate before any grant code exists.

- **Keep:** Owner-asks rows 1-4 unchanged (nothing narrowed). Toolchain preflight + stub DLL load proof (row 2). S1 log-only probe DLL (hook visibility, param layouts, requester attribution incl. other-player-closer case, sync/accepted-quantity semantics); if the reflected hook is bypassed, the native detour. S2 preferred delivery (replace only the spawn part of DropItem for accepted quantities; hands for hauling, inventory for ordinary, remainder vanilla; reentrancy guard; authority gate). S3 ladder on the host7 world copy: modded host + plain client, join/leave/rejoin, modded client on modded host, modded client on unmodded host. host7 build (no host1). One validator pass on real data. Keep PDB for symbolication. Separate repo mods/RecycleToInventory. Minimal `build.ps1` and thin `deploy-recycle.ps1` (install/remove). DECISIONS + GOTCHAS entries (native-bypass of reflected hooks; TryPickupItem leaves the ground actor).
- **Cut:** unit-test harness `RefundDeliveryTests.cpp`; build timing recording; the "refuse simultaneous Lua" guard; package-hash and Win64-hash rollback checks (replace with one look at Win64 + a launch with UE4SS removed); optional host1; ladder step "recycle during joining"; four-file module split (start with Mod.cpp + Recycle.cpp, split when it grows); a state machine for "unknown grant outcome" (one log line).
- **Defer (file to Docket, not built):** `run-recycle-test.ps1` (comes back if the validator can't run the ladder without it); TOOLS/TESTING/STRUCTURE/ARCHITECTURE/FEATURES/07-our-setup doc refresh; support-linked refund, back-to-back and save/reload cases (run one support-linked case if S1 shows a different refund path); spawn-then-destroy fallback (conditional: only if the preferred route fails concretely); keyed request-to-building association (only if S1 proves deferred execution).
- **Test cases kept:** ordinary, plank, stem refunds; one full-inventory/hands overflow case; one two-player attribution case.
- **Owner decision needed (blocks S3 legs 3-4 only):** identify the second test PC and OK a temporary mod install there ("host7 ONLY" vs a modded second client). Not needed for S1/S2.
- **Estimate:** S1 ~1-2 days incl. toolchain, S2 ~1-2 days, S3 ~0.5-1 day (Astra's numbers; S1 may expand if the native boundary is hard to find).

## Owner asks (verbatim)

| # | Owner's words (verbatim, with source) | Slice | Real-data acceptance check | Status |
|---|---|---|---|---|
| 1 | "a mod that when recycling furntiture/building parts, the parts would go into my inventory or held in my hand when it has stems/planks." (owner, 2026-11-30) | S1–S2 | Recycle existing furniture, plank construction and stem construction in the copied Oak Hill world; the actual deconstructor receives exactly the vanilla refund, with only unaccepted quantities remaining on the ground. | kept |
| 2 | Zero-touch rule: anything that ships must auto-load, need no load ordering, and nothing may break on join/drop (owner standing rule). | S1, S3 | Ordinary Steam launch loads the DLL; join, leave, rejoin and re-host require no loader intervention. | kept |
| 3 | Safe for a joined client: host with the mod, plain clients (no mod) must not crash or desync; and a client who has the mod must not break anything. (owner, 2026-11-30) | S3 | Plain client receives its refunds from the modded host; modded client is safe with both modded and unmodded hosts. Both peers agree on quantities and ground actors. | kept |
| 4 | Owner decision 2026-11-30: no more Lua attempts; plan the C++ route. | S1–S3 | Installed package contains the native DLL and no recycle Lua script; real deconstruction exercises the native hook. | kept |

**Needs owner OK before the affected multiplayer work:** identify the second test PC and authorize its temporary mod installation. This plan keeps all test-world hosting on host7; if “host7 ONLY” also prohibits a modded second client, that test leg remains blocked, not dropped. host1 is optional and requires first-use approval.

## Goal

Build a UE4SS C++ prototype that redirects authoritative building/furniture deconstruction refunds to the actual deconstructor’s hands or inventory, preserving vanilla refund quantities and dropping only unaccepted remainder. Target Grounded build `18247588`, UE `4.27.2-196638`, UE4SS `v4.0.0` with the Grounded configuration and `HookInitGameState=0`.

Diagnosis: none (new native implementation and feasibility probe; this plan does not claim to diagnose or repair the Lua-era access violations). No build or live test was performed for this plan.

## Placement

Use a separate mod repository at `mods/RecycleToInventory/`, following the existing two-repository layout. Keep machine-specific deployment in the root repository.

| Path | Responsibility and placement |
|---|---|
| `mods/RecycleToInventory/CMakeLists.txt` and template dependency metadata | DLL target, pinned UE4SS dependency, compatible configuration and symbol generation. |
| `mods/RecycleToInventory/src/Mod.cpp` | UE4SS entry points, initialization and hook lifetime only. |
| `mods/RecycleToInventory/src/DeconstructionHook.{hpp,cpp}` | Resolve and intercept native deconstruction/refund calls; carry proven requesting-player context. |
| `mods/RecycleToInventory/src/GameBindings.{hpp,cpp}` | Only the verified Grounded parameter layouts, component calls and item-state reads needed by this feature. |
| `mods/RecycleToInventory/src/RefundDelivery.{hpp,cpp}` | Capacity routing, accepted-quantity accounting and disposition of the original drop. |
| `mods/RecycleToInventory/tests/RefundDeliveryTests.cpp` | Focused tests of conservation, partial acceptance and reentrancy decisions. |
| `mods/RecycleToInventory/scripts/build.ps1` | Reproducible configure/build/package command, bounded parallelism and elapsed-time recording. |
| `mods/RecycleToInventory/docs/TOOLS.md`, `docs/TESTING.md`, `STRUCTURE.md` | Exact dependency versions, build commands, runtime acceptance procedure and module layout. |
| `scripts/ue4ss/deploy-recycle.ps1` | Deploy/remove this DLL package, verify hashes, and refuse simultaneous recycle Lua activation. |
| `scripts/ue4ss/run-recycle-test.ps1` | host7 test preparation, copied-save checks, interactive-session launch, evidence collection and cleanup orchestration. |
| `docs/research/recycle-to-inventory-cpp-probe.md` | Measured signatures, native call chain, attribution proof and grant contract. Raw evidence remains under `.tmp/`. |

Reuse `install-test.ps1` and `uninstall-test.ps1` unchanged where possible. `deploy-probe-mod.ps1` has a hardcoded `GroundedProbe` destination; do not grow it into a general deployment framework. Existing callers are historical plans, not native code.

No extraction from the abandoned Lua implementation: its scanning and attribution mechanism is superseded. Keep each code file below approximately 800 lines. Tradeoff: small, build-specific bindings are preferable to generating and maintaining a broad game SDK for this prototype.

### Toolchain

Use the official [UE4SS C++ template](https://github.com/UE4SS-RE/UE4SSCPPTemplate), but pin RE-UE4SS and its recursive submodules to **v4.0.0**, matching the installed log’s `30afe5ff` revision; record the full resolved SHA. Do not inherit the template’s current development revision.

The [v4.0.0 prerequisites](https://raw.githubusercontent.com/UE4SS-RE/RE-UE4SS/v4.0.0/README.md) require Windows, MSVC C++23 with toolset ≥14.43/compiler ≥19.43/VS ≥17.13, CMake ≥3.22, Rust ≥1.73, Git, and Ninja or the Visual Studio generator. Rust builds UE4SS’s PatternSleuth dependency; this mod needs no Rust source. Use `Game__Shipping__Win64`, matching the installed runtime and its CRT; generate the mod’s PDB without changing to an incompatible Debug configuration.

The local survey found no reusable UE4SS C++ project under `~/projects/*`. `mods/GroundedQoL/docs/TOOLS.md` describes the separate Node/retoc/UAssetGUI pak toolchain. Compiler availability and recursive source entitlement require preflight; neither was established here.

Default to host7’s 32 GB, with the game closed, one heavy job and initially two build workers. Planning allowance: 20–45 minutes for a cold SDK build, 1–5 minutes incremental, excluding downloads/tool installation; record actual timings. host1 is an optional alternative after first-use approval under the global `CLAUDE.md`, not an assumed dependency.

Load through:

`Maine/Binaries/Win64/ue4ss/Mods/RecycleToInventoryCpp/dlls/main.dll`

An empty sibling `enabled.txt` enables it without a `mods.txt` ordering dependency. Normal `dwmapi.dll` proxy loading supplies zero-touch startup; no injector or Lua companion. See the [C++ installation guide](https://docs.ue4ss.com/guides/installing-a-c%2B%2B-mod.html).

### The hook

The dump establishes function names and flags, **not signatures or an instigator**. Probe 2 registered hooks successfully but recorded no deconstruction invocations. C++ UFunction hooks can handle native-flagged reflected calls; they do not automatically intercept direct machine-code calls. The [upstream Grounded discussion](https://github.com/UE4SS-RE/RE-UE4SS/issues/626) explains that distinction.

S1 must establish:

1. Reflected parameter types, directions, sizes and return layouts for `Building:DropItem`, the deconstruction path and candidate grant functions.
2. Whether the C++ UFunction pre/post API sees real recycling. Registration success alone fails this gate.
3. If bypassed, follow the reflected native thunk to the actual implementation and inspect its callers. Resolve a build-specific signature using UE4SS’s scanning facilities; install a small native detour with a pinned hooking dependency. Require a unique match, verified instructions and a proven x64 signature before installing it. A reflected exec thunk is not automatically the native body.
4. Find the authoritative deconstruction request carrying the requesting controller/character and target building. Pass that identity through the verified call chain. Do not assume `Building.Instigator`, building ownership, the local pawn or the nearest player identifies the recycler.
5. Prefer scoped call context for synchronous execution. If execution is deferred, prove the game’s request-to-building association before adding a keyed lifetime mechanism. Never use a global “last player.”

Intercept the **actual refund entries already selected by vanilla**, preserving quantities, percentage rules and item metadata. `Item:GetRecycleReward` is a candidate to inspect, not proof that rebuilding a recipe produces the correct building refund.

Preferred delivery replaces only the spawn portion of `DropItem`, after proving its other side effects and return contract. Successfully accepted quantities never create a ground actor; rejected quantities execute the original drop path exactly once.

Fallback is permitted only if the probe proves the exact actor belongs to that refund call: allow spawning, invoke the game’s pickup once, verify the actual transferred quantity, then destroy the corresponding actor through the game’s authoritative destruction path. Prove destruction does not invalidate the transferred item. No global spawn notification, proximity matching or delayed building-disappearance inference.

Tradeoff: this fallback briefly creates an actor and needs stronger transfer/destruction evidence. Do not build both delivery paths unless the preferred path fails concretely.

### Hands versus inventory

For every refund entry:

- Ordinary item: attempt inventory acceptance.
- Hauling item, determined through the game’s item classification: fill compatible hands up to the effective `GetMaxHaulingAmount` and component capacity.
- Remaining heavy quantity: attempt inventory only if the game permits it.
- Remaining quantity: vanilla drop.

Use current component state, including existing stacks, occupied hands and installed hauling modifiers. Never force `bAllowHauledItems` or hardcode capacity.

Candidate APIs include `HaulingComponent:CanAddItem(s)/ServerAddItem`, `InventoryComponent:CanAddItem(s)/ServerAddItem/ServerCreateAndAddItem`, and `TryPickupItem`. Choose one verified grant route per destination. `InventoryComponent:AddItem` requires two parameters; their meaning must be recovered.

A boolean pickup result, an RPC call returning, or a surviving ground actor does not establish transfer quantity. Establish synchronous accepted-quantity semantics before enabling grants. Once a grant may have happened, neither retrying another add nor blindly executing the full vanilla drop is safe. An ambiguous contract fails the grant gate.

### Multiplayer

Grant only on the authoritative world and authoritative player components. A client instance performs no grants, spawn suppression, actor destruction or new RPC requests.

A host-only installation serves plain clients through existing game replication. A modded client joining an unmodded host remains inert and sees vanilla refunds. No custom replicated classes or client package dependency.

Revalidate the recipient at the transaction boundary; do not cache player pointers across sessions. Unattributed refunds and unrelated drops remain vanilla. Multicast deconstruction notifications must not trigger a second transaction.

## Sequence

### Slicing

1. **S1 — essential: probe DLL, approximately 1–2 engineering days plus toolchain setup.**  
   Establish the independent baseline first. Build the smallest log-only DLL and packaging; log verified hook arguments, refund entries, authority and requester context while always calling the original function. No grant, suppression or destruction code is active.  
   **Callers:** traced native deconstruction request and `Building:DropItem`; existing Lua scripts remain disabled.  
   **Fast gate:** compile/link, inspect exports and dependency configuration, deployment dry run.  
   **Owner-visible gate:** actual furniture, plank and stem recycling still drops vanilla; logs attribute each action correctly, including a plain client recycling while the other player stands closer. Missing attribution or native interception stops progression.

2. **S2 — essential: verified delivery, approximately 1–2 engineering days after S1 passes.**  
   Implement the proven grant contract and hands/inventory routing. Suppress only accepted quantities; retain original side effects and unaccepted drops. Add reentrancy protection around the same transaction. Implement the spawn fallback only if needed.  
   **Callers:** the proven refund hook calls `RefundDelivery`; `GameBindings` calls the selected native component functions.  
   **Fast gate:** build and focused quantity-accounting tests.  
   **Owner-visible gate:** solo real-world cases pass exact conservation and capacity checks, with no ground copy of accepted materials.

3. **S3 — essential: multiplayer, rollback and evidence, approximately ½–1 engineering day plus coordinated test time.**  
   Complete the ladder below, package DLL and matching PDB, and update documentation from measured results.  
   **Callers:** deployment/test scripts compose existing loader installation and removal; gameplay callers should remain unchanged unless a concrete failure requires correction.  
   **Fast gate:** package hash checks and install/remove round trip.  
   **Owner-visible gate:** every owner-ask row passes, including client-only installation being inert and normal launch after removal.

Estimates exclude substantial native reverse engineering if S1 cannot locate a reliable request/refund boundary. Report that result before expanding scope.

## Tests

Write focused conservation tests in `tests/RefundDeliveryTests.cpp`: zero/full/partial capacity, incompatible held type, rejected heavy inventory overflow, multiple refund entries, reentrant invocation and unknown grant outcome. Fixtures may exercise accounting but do not satisfy owner acceptance.

Real-data cases use existing furniture and construction in the copied world, with baseline counts recorded before changing the mod:

- Ordinary-only, plank and stem refunds.
- Empty, partially occupied and full inventory/hands.
- Two nearby players, with the non-deconstructor closer.
- Back-to-back deconstruction and support-linked refunds, preserving vanilla quantities and attribution.
- Ordinary dropped items, harvested materials and unrelated damage remain unaffected.
- Save/reload retains accepted inventory and hauling state without resurrecting ground copies.

### Host-crash risk and safe ladder

Use **host7’s copy of “Oak Hill, 50 days,” ID prefix `ID-5BC52532` only**. Verify the full local save path and backup hash; the ID alone cannot distinguish the copy from host3’s original. Never load or modify host3’s real world.

Run in order:

1. Log-only solo probe, then solo grants.
2. host7 modded host plus plain client; both players recycle.
3. Join, leave, rejoin, recycle during joining, then return to menu and re-host.
4. Modded client with the modded host7 host.
5. Modded client with an unmodded host7 host; vanilla behavior must remain intact.

Keep the current pak set constant. Prior v4 host-safety success supports starting this ladder; it does not establish native-mod safety.

The old v3 wrong-address `InitGameState` crash is separate from tonight’s v4 access violations. The supplied v1/v1.2 evidence places faults inside `UE4SS.dll` near spawned-item activity; without matching symbols, it does not prove the Lua header’s claimed scanning cause.

For any new crash, stop the ladder and preserve the dump, UE4SS log, configuration, exe/loader/mod hashes and matching mod PDB before removal. Symbolicate our frames; obtain matching UE4SS symbols if available, otherwise retain module-relative offsets. Do not resume grants after a caught access violation. A new crash requiring a fix goes through diagnosis and challenge before changing this plan.

## Verification

The implementer must document and run, from the new mod root:

- `cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Game__Shipping__Win64`
- `cmake --build build --parallel 2`
- `ctest --test-dir build --output-on-failure`

The build wrapper must reproduce these commands, package `main.dll`, and retain its matching PDB. Follow the [official C++ build guide](https://docs.ue4ss.com/guides/creating-a-c%2B%2B-mod.html); no local C++ build command currently exists in this repository.

Verify deployment/removal against a temporary game tree, then the approved real test installation. Confirm normal Steam startup, the exact loader revision/configuration, `HookInitGameState=0`, a single native recycle mod and no enabled recycle Lua attempt.

Any owner-only launch must be one prepared command through `run-recycle-test.ps1`, with the stage and approved endpoints already resolved. The orchestrator/validator performs gameplay interaction through available automation; do not substitute an owner click list. If that automation cannot perform the test, report the limitation before scheduling it.

### Uninstall and rollback

With the game closed, remove `RecycleToInventoryCpp` through its deployment script. Full cleanup invokes the existing manifest-driven `uninstall-test.ps1`, after archiving runtime evidence outside the removable loader directory.

Verify pre-install Win64 contents and hashes, unchanged paks, and ordinary Steam launch without UE4SS. The mod adds no custom save types; removal restores vanilla refund behavior. Materials already legitimately received remain ordinary game items. Restore only the disposable test copy when repeating cases.

Reconcile actual machine state before installation: `07-our-setup.md` still says all machines are loader-free and the host test is pending, which conflicts with tonight’s evidence. Do not treat that historical record as a current filesystem inventory or remove an unrecognized installation.

## Validation

- **Claim:** Real deconstruction refunds reach the actual recycler’s accepted inventory/hands destinations without loss, duplication, multiplayer disagreement or loader intervention.
- **Metric:** Per item type, `vanilla refund = inventory increase + hauled increase + remaining ground quantity`; zero ground quantity for accepted materials; correct recipient; zero observed crashes, hangs or peer disagreements across the ladder.
- **Method:** Independent `validator`, following `~/.claude/agents/validator.md`, measures the same copied Oak Hill save and pak set before and after. Before any developer dispatch, record pre-change SHA, save/package hashes, and real furniture/plank/stem cases. On the baseline, count vanilla refunds through visible pickup and inventory/hauling counts, then restore the disposable copy. On the candidate, repeat those cases and the Tests ladder, comparing both peers’ visible counts and remaining pickup objects; save/reload once. Screenshots/video and independently observed quantities are acceptance evidence; mod logs are diagnostic only. The orchestrator stages each package and rig because the validator does not install software. Baseline excludes the known-broken Lua grant mod.
- **Runs:** One deterministic acceptance pass per SHA, covering every listed case and topology; restore the same copied save between compared cases.
- **Target:** All quantity equalities hold, every accepted refund belongs to the deconstructor, accepted quantities have no surviving ground copy, client-only installation remains vanilla, and every lifecycle check passes.
- **Baseline:** pending

Allow 60–90 minutes for the coordinated multiplayer comparison. Missing test endpoints, unavailable interaction automation or inability to independently count refunds yields **INCONCLUSIVE**, not a reduced acceptance claim.

## Docs

- `docs/DECISIONS.md`: record the owner’s C++ decision, exact attribution requirement and selected delivery boundary.
- `docs/ARCHITECTURE.md`: add native UE4SS mods; distinguish the old v3 host defect from tested v4 configuration and remaining mod risk.
- `docs/FEATURES.md`: describe verified routing and full-capacity behavior only after validation.
- `docs/GOTCHAS.md`: document direct-native hook bypass, pickup-with-surviving-actor duplication, exact API signatures and symbol retention.
- `STRUCTURE.md`: add the separate native mod and root deployment/test responsibilities; refresh the stale layout.
- `07-our-setup.md` and `scripts/ue4ss/README.md`: record actual installation/removal state and the one-command workflow.
- Previous Lua plan/research: mark their feasibility assumptions superseded and link the native probe report.
- New mod `docs/TOOLS.md` / `docs/TESTING.md`: pin the toolchain and record reproducible build, validation and rollback commands.

Implementer tracks work through Docket: filtered discovery, `docket guide` before the first write, claim in the active worktree, release when finished, and `dk check` before pushing. Do not invent item IDs.

## Open questions / assumptions

- **Confirm with owner:** the second multiplayer endpoint and temporary client installation scope. No host3 real-world use or kids’ UE4SS installation is implied.
- **Native feasibility remains open:** exact `DropItem` signature, upstream requesting-player source, complete refund coverage, suppression side effects and synchronous accepted-quantity semantics. S1 resolves these; nearest-player attribution is not an acceptable fallback.
- **Toolchain access:** preflight existing access to recursive UE4SS dependencies. The upstream source route may require Epic/GitHub entitlement. Do not promise account linking can be scripted or silently introduce manual owner steps.
- **host1:** not required under the host7 assumption. First use requires owner approval; existing enrollment, if discovered, must be reconciled with the global build rule.
- **Scope remains prototype:** no configuration UI, refund tuning, general pickup system, broad SDK generation or Lua repair. Any inability to meet a kept owner ask blocks completion and requires a recorded owner decision before narrowing.