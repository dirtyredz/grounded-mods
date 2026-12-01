# Plan: first real UE4SS mod - 50 backpack slots via UE4SS Lua

Status: SUPERSEDED (owner, 2026-11-30): "the backpack mod doesnt need UE4SS leave it that way". Backpack stays pak-only (backpack-50.md, Slice A queued). Kept for the finding that MaxSize is per-player, not host-only. Original status: PLAN ONLY. Mode: prototype.
Parent: [ue4ss-v4-host-test.md](ue4ss-v4-host-test.md) (passed 2026-11-30: host-safe, auto-load, Lua probe ran; rounds A+B clean). Sibling plan: [backpack-50.md](backpack-50.md) (pak-only route, Slice A built, no tests run).
Size: **light.** One Lua file (~50 lines), one install-script extension, one test round like tonight's. No Astra draft or trimmer needed; Chosen scope below is the whole plan. If the probe in step 1 fails and the fallback needs new tooling, stop and re-plan.

## Owner asks (verbatim)

| # | Ask | How this plan accounts for it |
|---|---|---|
| 1 | "lets test it with our current mods and ue4ss / and if possible a small mod that uses ue4ss next" | Tests A+B done (5 paks + UE4SS v4 + log-only probe, host clean). This plan is the "mod that uses ue4ss next": the smallest useful one. |
| 2 | "i dont want to deal with running a loader and worrying about whos online and fixing if someone drops or joins mid game" (2026-11-29, paraphrase in parent plan) | Install path below: auto-load at launch, no ordering, nothing to do on join/drop. |
| 3 | "look into increaseing storage slots in the backback" / "Build ours, 50 slots (5 rows)" | The feature this mod targets; same acceptance as backpack-50.md (5 clean rows of 10, saves, death). |

## Finding that changes the framing (read first)

1. **The slot count is not host-only.** `InventoryComponent.MaxSize` on `BP_SurvivalPlayerCharacter` is a plain int, **unsynced and unsaved** (backpack-50.md evidence), and the inventory UI is client-side. So each PC applies its own 50. A mod running only on the host gives the host 50 slots and leaves clients at 40 with possibly clipped or hidden rows. "Host-only caveat" therefore means: **UE4SS must be on every PC that wants 50 slots** (same as the pak route, which also needs all four PCs matched). The tested result "clients stay plain" does not carry over: a client running this mod is a new, untested configuration (UE4SS on a client; the v4 test only covered UE4SS on the host).
2. **UE4SS does not replace the pak for the UI.** Row count, main-screen layout and the `PopulateItemGrid(4, 10)` bytecode constant live in widget assets. Lua can call `PopulateItemGrid` and move widget slots at runtime, but that is unproven (step 1). Pak-side stays: the UI edits (backpack-50.md Slice A UI rows) unless the Lua probe proves otherwise. Pak-only already gives the count too (its `MaxSize` row), so **UE4SS adds nothing for 50 slots by itself**; its real value is (a) survive game patches (property by name, not a byte pattern that goes stale), (b) one place to change the number, (c) a proving ground for host-authoritative mods. Recommendation to Skippy: treat this as a loader proof-of-use, and consider choosing a first mod that is genuinely host-only (changes server rules, not per-player UI) if the goal is "better mods than pak allows". Raise with the owner before building.

## Goal and acceptance

Prove a UE4SS Lua mod can do real work on the Grounded host and clients without breaking the owner's zero-touch rule.

- **Z (zero-touch):** with the mod installed, a normal Steam launch loads UE4SS and the mod (log lines `GroundedBackpack loaded`); no injector, shortcut, ordering, or action on join/drop/rejoin.
- **M (mod works):** with the mod active, the character's `InventoryComponent.MaxSize` reads 50 after spawn (logged), on host and on a client that also has the mod.
- **U (UI):** main inventory shows 5 clean rows of 10 and slot 50 is clickable. UI route is whichever of (a) pak UI rows from backpack-50.md or (b) Lua-driven works (decided by the probe).
- **S (safe):** same as tonight: no new dumps on either PC, real-world save hashes unchanged, throwaway world only, uninstall restores `Win64` listing, pak-only set back.
- Never targeted: more than 50, configurable counts beyond one constant, station screens (backpack-50.md Slice B).

## Chosen scope

**Keep:** the probe-first sequence; the log-only markers; the same test round shape as tonight; the existing install/uninstall scripts and manifest; one Lua file; the clients-also-run-UE4SS test (it is the only way to meet acceptance M and U).
**Cut:** a mod loader manager, per-mod config UI, hot reload, console, any `NotifyOnNewObject` beyond the two needed classes.
**Defer (Docket):** station screens; rollout to host3's family PCs (host6, host5); any second mod; diagnosing the host7 `ntdll 0x1a12d` event-log entries (owner ruled them a separate issue, 2026-11-30: not a test failure).

## Steps (light; one developer-light brief when approved)

1. **Probe (host7, solo, copied world, UE4SS on, no pak MaxSize row):** `GroundedBackpack` mod logs the current `MaxSize` of the spawned character (`NotifyOnNewObject("/Game/.../BP_SurvivalPlayerCharacter_C")`), then sets it to 50 and logs the readback. Pass: readback 50, no error. Fail: property not settable at that point (try on `ClientRestart`/begin play) or reverted; stop and report. Also log whether `PopulateItemGrid` is callable from Lua on the main inventory widget with `(5, 10)` and whether the grid then shows 5 rows (screenshot).
2. **UI route decision:** if step 1 shows Lua can fix rows and the 90 px offsets, ship Lua only; else keep the pak UI rows (backpack-50.md) and the mod handles only the count. Record the choice; do not build both.
3. **Deploy script:** extend `scripts/ue4ss/deploy-probe-mod.ps1` into a generic `deploy-mod.ps1 -Mod <name>` (copy folder to `ue4ss\Mods\<name>`, enable via `enabled.txt`, `-Remove`, `-DryRun`, ends OK/FAILED). Install on a PC = `install-test.ps1` then `deploy-mod.ps1`; both manifest-tracked; uninstall already removes runtime output.
4. **Test round (same as tonight, owner at host3 + host7):** host3 hosts the throwaway world with UE4SS + mod + 5 paks; host7 joins first without the mod (control: expect 40 slots on the client), leaves, then rejoins with the mod installed (needs host7 UE4SS installed too, installed in a closed-game window). Measure per criterion: Z via log lines on both PCs, M via logged readback, U via owner screenshots of the main inventory, S via dumps/event log/hash lists. Host and client crash folders both checked.
5. **Verdict and cleanup:** same as tonight (uninstall on both, hash check, report). A crash is a result: collect dump, uninstall, report; one fix and one re-run only (rig-defect cap).

## Install path that meets the zero-touch rule

- UE4SS ships as `dwmapi.dll` + `ue4ss\` in `Win64` (proxy DLL; the game loads it itself at launch; no injector). The mod folder sits under `ue4ss\Mods\<name>` with `enabled.txt`; no `mods.txt` edit needed (so manifest hashes stay valid).
- Same package on every PC that plays together; unmatched PCs show a different slot count. Join/drop is safe because nothing is order-dependent: each PC applies its own value at character spawn, independent of who else is online. A PC without the mod simply stays at 40 (to be observed in step 4, not assumed).
- Game updates: UE4SS may need a new config after a Steam build change; `install-test.ps1` already refuses on a build id mismatch, so a stale install fails closed.
- No autostart helper, no scheduled task, no owner action at join/drop.

## Risks

- UE4SS on a client is untested; first run is the test (step 4).
- `MaxSize` may be reset by the game after the mod sets it (character respawn, load); mod must re-apply on each spawn and on load.
- Pak and UE4SS both editing `MaxSize` is harmless if both say 50; do not run both with different values.
- Main-screen UI may stay 4 rows without the pak UI rows (slots 41-50 hidden), as with Nexus mod 167.

## Verification (fast gate, no game launch)

`luacheck`-style syntax load of the Lua file (or `lua -p`), `deploy-mod.ps1 -DryRun` against a fake `Win64` tree in TEMP, install-then-uninstall round trip on that fake tree asserting the listing restores. The game-launching round is the owner-gated test.
