## Chosen scope (lead, 2026-11-30, after plan-trimmer)

Mode: prototype. Owner-ask rows 1-4 kept, none narrowed (corner snap stays mandatory; cell-center-only needs owner OK).

- **Keep:** S1 light preflight (stock inputs/tool versions = feasibility report; list installed paks incl. FreeSlope/FreePlace overlap on the four tables, no baseline harness). S2 assets: BP_Door_Post_A clone, collapsed-mesh TS_EXT_Door_Grass_A_Post (beam/left jamb/wraps collapsed, NoCollision hulls), SHAPE_Pillar + pillar placement config (Cell slot, alternate None, Encouraged), origin-centred offset, bCanBeInstanced=false, one building row + one recipe row (Visible, Passages, 1 woven fiber, name reused "Door Frame"), added to the 4 tables. S3 packaging: ONE tool `doorpost.js` + `build-doorpost.ps1` (-DryRun, OK/FAILED), extract -> JSON -> patch -> to-zen -> retoc verify -> read-back asserts that throw; lean Zen import-map diff (stock + explicit additions, no bogus hash); trio to ignored dist/ with SHA256 list + Steam build. S4 owner solo test on the throwaway 'Oak Hill, 50 days' copy, UE4SS off: load, recipe appears, ghost+placed post snap at foundation/floor corners over 4 corners and quarter-turns, LODs show one jamb+wrap, collision, save/quit/reload keeps it, restore afterwards. Short test procedure (plan section or DOORPOST-TEST.md).
- **Cut:** fail-closed negative-test fixtures; full Zen bundle comparison (comes back only if the game rejects the paks); full provenance manifest; module split assets/mesh/verify (single doorpost.js, split past ~800 lines); the validator observing the owner's run (Validation = owner's live checklist is the acceptance; hashes re-checked).
- **Defer (Docket):** S5 (combined-pak logic, scaled-pillar fallback, UE 4.27 editor spike, multiplayer/host3 rollout); FEATURES/TOOLS/TESTING/README docs until after owner acceptance (STRUCTURE.md + DECISIONS/GOTCHAS short entries kept); damage/repair/recycle/support checklist extras; the remove-pak-and-reload uninstall test (a must-do before the pak is left installed or rolled out).
- **Heavy-job rule:** builds BelowNormal, one job; host7 is reserved for the Command Deck release build for ~30 min tonight and the owner's MP session may be live: no game launch, no installs into Paks; offline work only until Skippy relays host7 free.

## Owner asks (verbatim)

| # | Owner's words (verbatim, with source) | Slice | Real-data acceptance check | Status |
|---|---|---|---|---|
| 1 | "ok next mod attempt. I want a POST, a new building piece essentialy i want one edge of the door frame block" (owner, 2026-11-30) | S2–S4 | Build a separate piece showing one stock door-frame jamb and its wrap in the copied owner world. | kept |
| 2 | "i like the corner but want it to snap so lets test with corner first" (owner, 2026-11-30): the post uses a pillar-style CORNER slot and MUST snap to the build grid like the game's own corner pieces. | S1–S4 | Ghost and completed post snap to the intended floor/foundation corners without manual positioning; rotation preserves alignment. | kept |
| 3 | Zero-touch rule (standing): ships as a pak, no loader, no load ordering; v1 reuses an existing display name ("Pillar" or "Door Frame"). | S3–S4 | Load the packaged trio with UE4SS off and no manual ordering; menu uses the existing “Door Frame” text. | kept |
| 4 | All PCs run the same mod set (standing); test solo on a throwaway copy of a world ('Oak Hill, 50 days' copy on host7), UE4SS off. | S4 | Owner tests that copied world solo; any later multiplayer rollout uses the same tested DoorPost hashes on every PC. | kept |

**Corner acceptance is mandatory.** Stock pillars serialize `Cell`, not a literal `Corner` slot. Reusing that implementation is proposed; accepting a post that only occupies the cell center would require owner OK. No such narrowing is authorized.

### Closure evidence (per owner ask; rows above kept verbatim)

State as of 2026-12-01. Tested trio: pak 75E714457725, ucas 24293A278454, utoc 8068163CB9EA (build 51790a1).

| # | Disposition | Evidence |
|---|---|---|
| 1 | PASS | Owner live test of 51790a1 on host7, 2026-12-01 about 12:05 AM CT, copy world: "post looks good". One jamb, no rope ring, stays a post after build and after save/reload, collisions OK (relayed by Skippy from the owner). |
| 2 | PASS | Same test: snaps to corners. |
| 3 | Zero-touch part PASS; existing-name part AMENDED by owner | Zero-touch: pak only, UE4SS off, no manual ordering, boots. The "reuses an existing display name" acceptance was superseded by the owner amendment below; result is own name "Wooden Post" (string ids 90001/90002) and own icon, live-tested in the same run. |
| 4 | Copy-world solo test PASS; rollout PARTIAL, items OPEN | Solo test on the copy world on host7: PASS. Same-set rollout (owner decision 2026-12-01: "ship the door post to host3 and host5 and keep it installed on host7; host6 not named, left alone"): host3 installed and hash-verified (pak 75E714457725, ucas 24293A278454, utoc 8068163CB9EA, bad=0 at 12:12 AM CT). host5: OPEN (install in progress). host6: not included by owner decision. Multiplayer test: OPEN (dk-285849a4). Remove-pak-and-reload uninstall test: OPEN (dk-c6e1ef69, P2), originally required by this plan before leaving it installed or rolled out; waived for this rollout only by the owner decision below. |

### Owner decision: waiver (rollout)

Owner decision (relayed via Skippy, 2026-12-01, about 12:2x AM CT, from the owner's own choice card): "Door post: I waive the validator and the uninstall/reload test for this rollout. Record it as my decision and finish the sign-off and push." This waives the independent validator and the plan's remove-pak-and-reload requirement FOR THIS ROLLOUT ONLY. The uninstall/reload test stays OPEN (dk-c6e1ef69, now P2), as do host5 install and the multiplayer test (dk-285849a4).

### Owner amendment (row 3, existing display name)

Owner (via Skippy, 2026-12-01): "do NOT use 'Stem Pillar'. It's already an existing item ... Give the post its own name ('Wooden Post' ...) via our own text entry". The owner then asked for its own icon ("our own icon ... a distinct icon ... not a reused vanilla one"). This replaces row 3's "reuses an existing display name" acceptance with: own name "Wooden Post" (string ids 90001/90002) and own icon. Live-tested 2026-12-01 about 12:05 AM CT: "post looks good".

## Goal

Produce a pak-only prototype adding one door-frame jamb as a separate buildable, with its axis aligned to a genuine corner snap point. Prove packaging offline, then let the owner’s copied-world test decide whether the snapping and new-package loading work.

Diagnosis: none (new feature; existing feasibility evidence informs the prototype).

## Placement

Keep the prototype in **`mods/GroundedQoL`**, producing a separate `zzDoorPost_P` container. This is the established home for stock-asset patch tooling.

| New or changed path | Responsibility and placement rationale |
|---|---|
| `docs/plans/door-post.md` | This implementation specification in the workspace’s existing plans directory. |
| `mods/GroundedQoL/scripts/pak/build-doorpost.ps1` | Stock extraction, tool invocation, packing, verification and artifact manifest. Reuse `scripts/lib/owner-run.ps1`. |
| `mods/GroundedQoL/tools/pak/doorpost/assets.js` | Source-asset declarations and explicit BP/building/recipe graph edits. |
| `mods/GroundedQoL/tools/pak/doorpost/mesh.js` | Validated LOD section edits and collision-element settings. |
| `mods/GroundedQoL/tools/pak/doorpost/verify.js` | Independent assertions against stock and packaged read-back, including package references and Zen import/bundle integrity. |
| `mods/GroundedQoL/docs/DOORPOST-TEST.md` | Exact staging, copied-world acceptance, removal and restoration procedure. |
| Living docs listed below | Record placement, constraints and observed results. |

Generated assets, JSON, logs and raw chunks remain under ignored `.tmp/doorpost-build/`; the tested trio and build/hash manifest go under ignored `dist/`.

No changes to `patch-qol.js`, `transplant-bp.js`, `qol-values.json`, the main build, or existing installers. Their current callers remain unchanged. `install-paks.ps1`, `solo-test.ps1`, `backpack-solo.ps1` and root staging scripts hardcode other pak names and cannot serve as DoorPost verification unchanged.

**Tradeoff:** a content prototype lives beside QoL tooling to reuse the established pipeline. It remains a separate package and responsibility-named module set. No existing implementation needs extraction for this scope; keep every new code file below approximately 800 lines.

### Asset placement and snapping decision

Ship two new packages:

- `/Game/Blueprints/Items/Buildings/BaseBuilding/BP_Door_Post_A`, cloned from stock `BP_Door_Frame_A`.
- `/Game/Art/Items/Buildings/TS_EXT/EXT_Doors/TS_EXT_Door_Grass_A_Post`, derived from the stock frame mesh.

Override these four stock tables, adding `DoorPostGrass` consistently:

- `/Game/Blueprints/Items/BuildingTables/Table_Buildings_FortBuilding`
- `/Game/Blueprints/Items/Table_AllBuildings`
- `/Game/Blueprints/Items/BuildingRecipesTables/Table_BuildingRecipes_FortBuilding`
- `/Game/Blueprints/Items/Table_BuildingRecipes`

Reuse **`SHAPE_Pillar`**, including its reference to `SUPPORTFROM_Pillar`; neither stock asset is modified.

Evidence from `.tmp/post-feasibility/json/SHAPE_Pillar.json`:

- Eight snaps: XY combinations `{0,1} × {0,1}`, at Z `0` and `2`.
- Occupancy: `Cell(0,0,0)`, `Cell(0,0,1)`, `Floor(0,0,1)`.
- Support references: cells above/below and floors at Z `0` and `2`.

The pillar building row uses `SlotType=Cell`, alternate-slot enabled with alternate `None`, `EmbedMode=Encouraged`, zero placement offsets and vertical-only zoop override. Copy that **placement configuration** into the new row, replacing the frame’s wall configuration. Keep `bAutoPlacementLocations=true`.

No literal `Corner` slot was found in the inspected stock shape names or building-table enum names. `GlobalBuildingData.BaseCellSize=(300,300,300)` is serialized, but the native conversion of shape coordinates is not established. Do not infer world distances by multiplying shape coordinates by 300.

### Jamb alignment

Keep the right jamb and right wrap. The actual section/material mapping is:

| Part | Section | Material index |
|---|---:|---:|
| Left wrap | 0 | 0 |
| Right wrap — keep | 1 | 1 |
| Left jamb | 2 | 3 |
| Right jamb — keep | 3 | 4 |
| Lintel | 4 | 2 |

Collapse materials **0, 2 and 3**, preserving materials **1 and 4**, in all six LODs. Assert this mapping rather than confusing section numbers with material indices.

Use the retained right-jamb collision hull’s XY midpoint as the post axis. Replace `Building_GEN_VARIABLE.RelativeLocation` with the negative of that midpoint in XY, Z unchanged—approximately `(0,-134.7,0)` cm, calculated from stock rather than rounded constants. Keep the actor/root transform unchanged. This targets the shape’s lower origin snap `(0,0,0)` and moves rendering, collision and sockets together.

Do not copy the pillar mesh’s raw offset: its component offset is approximately `(69.76,76.21,0)`, and its visible center is near `(69.28,72.65)`, away from the origin. Likewise, replace rather than add to the frame’s existing offset.

“45 cm” is nominal: the retained collision hull is approximately 45 × 43 cm; the irregular rendered stem reaches approximately 58 cm across X. Preserve the stock jamb’s proportions.

**Tradeoff:** the narrow post inherits the pillar shape’s broader occupancy. Whether origin-centered geometry snaps at the owner’s intended corners, allows neighboring walls and stacks correctly is a live gate—not an offline conclusion.

## Sequence

1. **S1 — essential: establish stock baselines and compatibility.**  
   Validate stock-only inputs, tool versions, source layouts and the pillar/frame placement differences above. Inventory packages in the intended installed mod set before staging.

   Main QoL packages do not overlap the proposed six packages. However, optional `zzGroundedQoL_FreeSlope_P` modifies building tables and can overlap; inspect FreePlace and other installed containers too. Do not resolve overlaps through filename ordering or silently remove another mod.

   Existing callers: none change.

2. **S2 — essential: generate the post graph and geometry.**  
   Clone fresh stock assets; never consume scratch experiment output.

   - Rename package/class/export identities and self-references explicitly.
   - Set BP `BuildingData.RowName=DoorPostGrass`, the new mesh, `Shape=SHAPE_Pillar`, the calculated component offset and `bCanBeInstanced=false`.
   - Retain frame health/support defaults and `LD_Door_Frame_A` for this prototype. Do not claim full pillar foundation/load-bearing behavior.
   - Collapse the three unwanted material groups in every LOD. Disable the lintel and left-jamb convex elements using their serialized collision setting; preserve the right hull.
   - Add building rows with the pillar placement configuration, new actor/model-viewer mesh, existing frame name/icon and no flipped actor.
   - Add recipe rows with `Building.RowName=DoorPostGrass`, visible availability, no meta-building grouping, existing Passages category and a provisional cost of one woven fiber.
   - Retarget the nested recipe property structurally. The scratch `addrow.js` failed this operation.

   Existing runtime consumers change through the new table rows: menu recipe lookup → building row → new BP → new mesh and stock shape.

   **Tradeoff:** retained frame LiteData still identifies stock frame resources. Disabling instancing avoids the known combined-mesh path, but distant rendering and reload must explicitly prove the frame does not reappear. Construction animation may remain imperfect.

3. **S3 — essential: package and enforce the offline gate.**  
   Implement a standalone PowerShell 5.1 build with `-GameDir`, `-ToolsDir` and `-DryRun`, paths relative to the script, logging and final OK/FAILED status.

   Extract stock → dump JSON → baseline checks → patch → serialize → `retoc to-zen` → `retoc verify` → extract and inspect the built container alongside stock global containers.

   Validate all six packages and the complete intended changes. Publish output to `dist` only after the gate passes. Record source hashes, Steam build, tools, code revision, package inventory, trio sizes and SHA256 hashes.

   The existing transplant tool is **not** a fallback for renamed packages: it preserves stock identities and supports same-size edits. Unexpected import/bundle corruption stops this slice.

   Existing callers: only the new build calls the new modules and existing logging helper.

4. **S4 — essential: owner’s solo acceptance and removal experiment.**  
   Write and follow `DOORPOST-TEST.md`. With Grounded closed, preserve original saves and pak state, stage only the verified DoorPost trio, and confirm UE4SS—including injection/watchers—stays off.

   Run the checklist below on the host7 copy of “Oak Hill, 50 days.” Keep the original world untouched. Freeze the exact tested binaries; `to-zen` output is not byte-deterministic.

   Existing callers: no automatic rollout or synchronization scripts run.

5. **S5 — optional: compatibility and fallback work after evidence.**
   - If an overlapping pak is required in the actual test set, a stock-derived combined build becomes necessary **before that set can pass**. Preserve both intended changes with one installed writer per package; this is not a load-order workaround.
   - A stock stem-pillar mesh scaled approximately `(0.36,0.36,1)` can isolate custom-mesh failures. Calculate its translation after scaling. It is a diagnostic fallback; substituting its appearance for a door jamb requires owner OK.
   - A UE 4.27 editor-cooked mesh is reserved for collision/render failures. It requires a separate toolchain spike and the same package/live gates.
   - Multiplayer testing and rollout follow solo acceptance, using identical tested DoorPost binaries everywhere.

**Size and ETA:** large prototype; approximately 4–6 engineering hours for S1–S3 and documentation, plus 30–45 minutes for the first owner test. Allow another 1–2 hours for one geometry/placement iteration. New-package loading failures, combined-pak work or an editor setup are separate estimates.

**Cut from v1:** additional materials/tiers, custom localized text, new icon art, flipped variants, custom SHAPE authoring, construction-animation polish, instancing optimization and loader-based workarounds. Corner snapping itself is not cut.

## Tests

Place automated checks in `tools/pak/doorpost/verify.js`, invoked by the build. Use freshly extracted real stock assets and final package read-back; no synthetic substitute establishes acceptance.

- Assert six LODs, five validated disjoint sections per LOD, correct material mapping, bounded vertex reads/writes and unchanged non-position render bytes.
- Assert kept geometry remains stock-sized, unwanted sections are degenerate, the retained collision hull remains enabled, and component alignment matches the calculated axis.
- Assert one new row per table, preserved original rows, matching parent/composite additions and both recipe references targeting `DoorPostGrass`.
- Assert new package/class identities, reachable actor/mesh references, selected shape, placement fields and disabled instancing.
- Compare Zen imports, exports and bundle relationships against stock plus explicit expected changes. Checking only counts or the known bogus hash is insufficient.
- Exercise fail-closed checks using disposable copies of real extracted inputs: missing expected section, duplicate destination row, unresolved reference and unexpected source layout must fail.
- Preserve failed outputs and reports.

The feasibility mesh and BP round trips are supporting evidence, not tests of the final corner configuration.

## Verification

No build, installation or game test was performed during planning.

From `mods/GroundedQoL`, the implementer must run the new commands:

- `powershell -File scripts\pak\build-doorpost.ps1 -GameDir ~\projects\Grounded\.tmp\stock-paks -DryRun`
- `powershell -File scripts\pak\build-doorpost.ps1 -GameDir ~\projects\Grounded\.tmp\stock-paks`

Use the documented toolchain: retoc 0.1.5, UAssetGUI 1.1.0 and Node 22.x. Existing command forms are `retoc to-legacy --version UE4_27`, UAssetGUI `tojson`/`fromjson`, and `retoc to-zen --version UE4_27`; no `.usmap` is required. The new build must wait for every process and propagate failures.

The owner’s live checklist:

1. Launch interactively with UE4SS off; reach the menu and load the copied world.
2. Find the separate “Door Frame” recipe; verify it creates the post rather than another frame.
3. On actual foundations/floors, test all four corners, neighboring tiles and each quarter-turn. The ghost must visibly snap; the completed post must occupy the same position without manual nudging or orbiting during rotation.
4. Compare with a stock pillar, then test vertical stacking, adjacent walls and a nearby door frame. Record occupancy restrictions separately from visual alignment.
5. Complete construction. Confirm one jamb and wrap at close and distant LODs; no lintel, second jamb, full-frame instance or unwanted shadow returns.
6. Walk and jump through the removed lintel/jamb regions; collide with and interact with the retained post.
7. Damage, repair, recycle and rebuild. Check resource consumption/refund and support behavior.
8. Save, fully quit and reload with the pak: post identity, alignment and appearance persist.
9. Duplicate that post-containing test save again. Remove the DoorPost trio with the game closed, then load only this disposable copy. Require no crash/hang and intact unrelated structures; record missing-post behavior. Do not overwrite the preserved pre-uninstall copy.
10. Restore the original pak state and confirm no test changes reached the original world.

A mounted `.ucas` or successful read-back alone does not satisfy this checklist.

## Docs

- Root `STRUCTURE.md`: add this plan to the plans layout.
- Mod `STRUCTURE.md`: list the standalone builder, DoorPost modules and test checklist.
- Mod `docs/DECISIONS.md`: record stock pillar shape, origin-centered jamb, separate container and prototype tradeoffs.
- Mod `docs/GOTCHAS.md`: document material-index mapping, recipe retargeting, broad occupancy, FreeSlope overlap and observed uninstall behavior.
- Mod `docs/FEATURES.md`: mark offline-proven and owner-verified states separately.
- Mod `docs/TOOLS.md` and `docs/TESTING.md`: add exact DoorPost build and acceptance entry points.
- Mod `README.md`: add prototype installation/removal guidance after acceptance.
- Root `07-our-setup.md`: update only after an actual installation changes machine state.

The prior-art report is stale where it says new BP/mesh copies necessarily require an editor, table round trips remain untested, or mappings are required. The later asset report and local tagged-property evidence supersede those statements. Absence of discovered public precedent remains limited evidence.

## Open questions / assumptions

- **Corner behavior:** plan under the assumption that `SHAPE_Pillar` plus an origin-centered jamb can meet the requested visible corner snapping. Only the live test can establish this. A cell-center-only result fails; changing that acceptance requires owner OK.
- **Runtime unknowns:** new-package resolution without registry additions, per-hull collision handling, retained LiteData behavior, native snap-coordinate interpretation and uninstall handling remain unproven.
- **Prototype defaults:** reuse “Door Frame,” its icon, one woven fiber and frame health/support behavior. These are provisional implementation choices, not balance or structural-capacity claims.
- **Compatibility:** the setup document does not list FreeSlope among the installed baseline mods, but the actual container inventory governs staging. Required conflicting features must be combined, not silently disabled.
- **Plan persistence:** intended destination is `docs/plans/door-post.md`; this session is read-only, so this specification has not been saved there.
- **Docket:** filtered access returned `DOCKET_NOT_A_REPO`; no item was claimed or changed. In the writable implementation worktree, run `docket guide` before the first item write, claim through `dk`, release when finished and run `dk check` before pushing.

## Validation

Validation: waived by the owner, see decision. Owner decision (relayed via Skippy, 2026-12-01, about 12:2x AM CT, from the owner's own choice card): "Door post: I waive the validator and the uninstall/reload test for this rollout. Record it as my decision and finish the sign-off and push." This waives the independent validator and the plan's remove-pak-and-reload requirement FOR THIS ROLLOUT ONLY. The uninstall/reload test stays OPEN (dk-c6e1ef69, now P2), as do host5 install and the multiplayer test (dk-285849a4).

The text below is the original validation bar, kept for the record and for any later rollout.

- **Claim:** A pak-only new door-jamb buildable loads and snaps at the owner’s intended grid corners, behaves correctly through save/reload, and permits the tested world copy to load after removal.
- **Metric:** Pass/fail for each of the ten live checkpoints, including every tested corner and quarter-turn; packaged trio SHA256 identifies the artifact.
- **Method:** On host7, the owner stages the verified trio and performs the Verification checklist exactly on a throwaway copy of “Oak Hill, 50 days,” UE4SS and injection off. The independent `validator` described in `~\.claude\agents\validator.md` observes and records the actual run, environment, artifact hashes and checkpoint evidence. It does not install the mod or substitute implementer claims for observation. Missing live evidence yields INCONCLUSIVE.
- **Runs:** One complete deterministic acceptance pass per candidate artifact; repeat affected checks after any change.
- **Target:** All checkpoints pass; genuine corner snapping is mandatory. No crash/hang, invisible blocking remnants, full-frame reappearance or damage to unrelated structures in the tested removal copy.
- **Baseline:** n/a — new feature. The live owner test is the acceptance.