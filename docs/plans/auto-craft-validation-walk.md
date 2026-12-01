# Scripted owner walk: auto-craft + Assign Chest (about 15 min)

Build under test: 205712B5 (autocraft-m2 @ 19741d2) on host7. The lead copies AutoCraft.log (and runs out\reflection_check.exe where marked [CK]) after each block into .tmp\walk-<step>.txt; the validator reads those captures. One line per step: do this, you should see that. Say "next" after each block; say what failed in your own words.
Setup: load the world; a Refinery, a Spinning Wheel, two storage chests nearby (A, B), plus one more machine.

1. Open the Refinery: AUTO and ASSIGN CHEST buttons are there with the screen, nothing moves. Close, reopen 3 times. [CK]
2. Open the Wheel: same; AUTO is never grey. Reopen 3 times, alt-tab once with the screen open: buttons stay.
3. On the Wheel click a recipe, click AUTO: gears show on that row; close and reopen: that recipe is highlighted and AUTO is on. Click AUTO again: it turns off.
4. Turn AUTO on, with NO chest assigned: items appear in the machine queue and stop at 5/5; take one: it resumes.
5. Click ASSIGN CHEST on the Wheel: the screen closes in about half a second, text "Point to a chest", mouse-look is back.
6. Look at chest A, then B, then empty ground: green line machine to chest, "[F6] ASSIGN CHEST" in the bar only while a chest is aimed. Do NOT press Esc yet. [CK while aiming]
7. Press F6 at chest A: line stays about 1 s then goes, "Chest assigned". E still opens chests normally.
8. Reopen the Wheel: buttons now read UNASSIGN CHEST and SHOW ATTACHED CHEST, nothing shifted. Output items now arrive in chest A (watch a batch).
9. Click SHOW ATTACHED CHEST: screen closes, line shows until you open any screen (open the inventory: the line goes, and stays gone).
10. Click ASSIGN CHEST again, press Esc: "Assign chest cancelled", no line, link to A unchanged.
11. Reopen, click UNASSIGN CHEST: screen stays, SHOW disappears without shifting, AUTO and recipe unchanged; output stays in the machine.
12. Repeat steps 5-9 on the Refinery with chest B: reassign works; start Assign on the Wheel then open the Refinery: never two lines.
13. Press F10 anywhere (world and machine screen): nothing happens. Space CRAFT, W TAKE ALL, Esc CLOSE still work on a machine screen.
14. Capacity check on the Refinery with chest B: leave room for four outputs only: no new batch starts and no ingredients are used for 10 s; free room for five: exactly one batch arrives.
15. Save, quit the game fully, relaunch, load: both machines keep recipe, AUTO and chest; SHOW draws to the same chest; one more batch arrives. [CK]

## Added leg (2026-12-01, owner question "does the machine still work when I'm not near it?")
- **FAR-AWAY:** with AUTO on and a recipe running, walk the player beyond maxPlayerDistance (default 2000 cm, vanilla route) or into another area. Expect log state `WaitingPlayer: local player not within maxPlayerDistance` and NO new batch; come back, expect resume without toggling AUTO. Record also what happens to a batch already in the production queue and to output draining to the assigned chest while far away. Status: UNTESTED before this leg (design says AFK/unloaded-chunk operation is out of scope).
