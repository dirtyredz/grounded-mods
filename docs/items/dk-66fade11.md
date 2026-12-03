---
id: dk-66fade11
type: task
created: 2026-12-03
status: todo
since: 2026-12-03
area: autocraft
priority: P2
rank: zzw
parent:
fixes: []
blocked_by: []
relates: []
---
# Limiter: HAVE/cap on vanilla route includes the player's backpack

GetItemCount (CacheInventories pool count) includes backpack/carried items; no way found to exclude. Owner saw HAVE 117 with 110 in chests + 5-7 on person. Find a separate count or subtract the player's own inventory.
