## Entry 4556 — 2026-12-08 23:50 PST — PB6952: a landed report's not-started notes are cluster work, and the PB3160 campaign plans again

Two wave units planned the PB3160 campaign and got 0 groups. The cause was not the one-file merge the note first guessed. Wave
20262394 group A's report is READY, and its branch landed with PB6925. It names ten suite notes as not started.
`plan_held` still gave those notes a finisher, through the arm "branch LANDED and the report says not started". A finisher
group is never split, so one group held notes from four depths of the chain. PB4686 in it waited on PB4685 outside it,
and PB4685 waited on PB4696 inside it.

The arm is gone. A READY or DONE report on a landed branch leaves nothing to continue, so its open notes go to the cluster
arms by depth. `Report.not_started` lost its last reader and is deleted. A drift case fails with the old arm and passes
with the fix. On the branch, `plan_wave.py --cluster PB3160 --dry-run` plans one group of ten notes.

