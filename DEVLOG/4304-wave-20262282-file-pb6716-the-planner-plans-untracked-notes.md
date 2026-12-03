## Entry 4304 — 2026-12-02 23:21 PST — Wave 20262282: file PB6716, the planner plans untracked notes

The loop's wave unit planned wave 20262281 from a main checkout holding four untracked kb/Work notes (PB6711 to PB6714,
committed nowhere). Two of its three groups were built from those notes alone, and their specs named a contract file that an
implementer worktree cut from origin/main does not have. The unit released the wave (`plan_wave.py --release 20262281`) and
re-planned from the planner's own clusters file with the four ids removed. The result was wave 20262282, one group (PB5761,
PB6472, PB6678), and the unit launched it. PB6716 records the defect: `clusters.load_notes` reads the working tree, not
origin/main, which is every worktree's base.

