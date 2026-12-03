---
id: dk-c3bb819b
type: task
created: 2026-12-03
status: todo
since: 2026-12-03
area: autocraft
priority: P3
rank: zn
parent:
fixes: []
blocked_by: []
relates: []
---
# Limiter: typed number box for reserve/cap (not built; SpawnObject EditableTextBox unproven)

Owner's v2 UI uses -10/-1/+1/+10 steppers only. A typed box was skipped: creating UMG EditableTextBox from native code and routing OnTextCommitted is unproven. Reflection step 17 prints the classes. See docs/plans/auto-craft-limiter.md live result 2026-12-03.
