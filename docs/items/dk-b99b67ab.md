---
id: dk-b99b67ab
type: task
created: 2026-11-29
status: todo
since: 2026-11-29
area:
priority: P3
rank: t
parent:
fixes: []
blocked_by: []
relates: []
---
# Grounded scripts: 3 review P2 cleanups

Paths now live in mods/GroundedQoL (its own repo). Non-blocking P2s from the 2026-11-29 structure review (SOUND): (1) build-groundedqol.ps1:24 and solo-test.ps1:28 repeat the GameDir default and hardcode zzGroundedQoL_P: move to a shared place when a third script needs them. (2) tools/pak/patch-qol.js:42 read(dir,row,doc) has an unused dir parameter. (3) solo-test.ps1:106 leaves the game running if the watch loop throws or a crash leaves it hung, so finally cannot delete the locked pak files; add a kill in finally.
