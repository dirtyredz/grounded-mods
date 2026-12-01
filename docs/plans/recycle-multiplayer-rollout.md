# Recycle-to-inventory: multiplayer check and rollout (plan only)

Status 2026-11-30: DLL prototype (mods/RecycleToInventory 79fffeb, dwmapi.dll proxy) live-tested solo on host7: ordinary refunds reach inventory, stems/planks reach hands, hands-full falls back to vanilla ground drop. Nothing built or rolled out beyond host7's test; host7 is back on the shared set (no proxy).

## Owner asks (verbatim)

| # | Owner's words | Check on real data | Status |
|---|---|---|---|
| 1 | "a mod that when recycling furntiture/building parts, the parts would go into my inventory or held in my hand when it has stems/planks." | Solo live test 2026-11-30 | solo PASS (owner: "looks like it worked"); multiplayer pending |
| 2 | Zero-touch rule (no loader ordering, nothing breaks on join/drop) | Ordinary Steam launch loads the proxy; join/leave/rejoin | launch PASS; join/leave pending |
| 3 | Host with the mod must not crash/desync plain clients; a modded client must not break anything | Ladder below | pending |
| 4 | No more Lua; C++ only | Package contains only the DLL | PASS |
| 5 | "All PCs always run the same mod set" (standing rule) | Install on every PC or none | governs rollout |

## Do clients need the DLL?

Reasoning from the RE (to be proven by the ladder): all hooks sit on server-authoritative functions (deconstruct handler, CancelBuild, DropItem with the player as an argument). Grants happen in the host's game state and replicate through normal inventory/hauling replication. So a host-only install should serve plain clients. On a client the hooked functions do not run for other players' actions (a client calling Interact goes through the server RPC), so a modded client on an unmodded host should be inert. Not yet proven; two risks: (a) the first test only exercised the host's own character, so the "player" argument for a remote client is untested; (b) hands/inventory replication of the TryPickupItem path for a remote client.

## Ladder (when the owner OKs a second PC; host3 is offline, host7 hosts the world copy 'Oak Hill, 50 days')

1. Modded host7 host + plain second client: client recycles a chair, a plank piece, a stem piece; host recycles too. Check the client's inventory/hands and ground, both peers agree.
2. Join/leave/rejoin during and after recycles; return to menu and re-host.
3. Modded client joining an unmodded host: recycle as the client; vanilla behaviour, no crash.
4. Full-inventory ordinary overflow case (kept from the Chosen scope) on the host.
Needs an owner decision: which second PC and OK to install the proxy there temporarily (host6/host5 via the kids' sync script are candidates; host3 is the real host and is offline). A second client is the only blocker.

## Rollout: DLL alone vs pak + DLL

Recommendation: **DLL alone.** The DLL already sets bDropToInventory per call and routes hauling items to hands, so it covers ordinary items everywhere, including chairs/beds/storage which the minimal pak (344/585 BPs) does not reach. The full pak (580/585) would add a second mechanism for the same job, unproven in game, and a pak that edits ~60 blueprints risks conflicts with zzGroundedQoL_BP_P. Keep the pak (built, not installed, .tmp/pak-recycle/dist*) as a fallback only if the DLL route fails for clients.

Rollout steps (only on the owner's "launch it everywhere"; all PCs same mods): install `Win64\dwmapi.dll` + PDB via scripts\deploy.ps1 (-Apply) on host7, host3 (game closed there), host6, host5; UE4SS stays off everywhere (it uses the same dwmapi.dll slot; deploy refuses to overwrite a non-ours dwmapi.dll). Rollback = deploy.ps1 -Remove. Combine with the pending backpack rollout (dk-365f3b48) as one pass.

## Open items
- Game-update fragility: AOB signatures break after a patch; the DLL then installs no hooks and logs it (vanilla behaviour). A patch-day check = run aobcheck against the new exe.
- Per-item unknown: item stacks partially accepted by TryPickupItem (not analysed).
- Deploy script needs a copy-for-other-PCs path (host3/kids) like stage-host3.ps1.
