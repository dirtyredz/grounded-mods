# ROADMAP

Direction only; actionable work is in Docket (`dk list`).

1. **GroundedQoL pak, slice by slice** (one pak `zzGroundedQoL_P`): checked-in build script
   (extract, JSON patch, fromjson, to-zen) for the 12 assets; then storage, coziness, hauling,
   StorageRadius, each tested single-player with UE4SS disabled.
2. **Host + client test** on host3 (host) and host7 (client) with both on the same pak.
3. **Retire orax QoL / UE4SS on the host** once the pak covers features 1-4; keep Achievement
   Enabler and AutoPickUp (paks).
4. Later: pallet item-count display (not pak-feasible as a simple override; needs research).
