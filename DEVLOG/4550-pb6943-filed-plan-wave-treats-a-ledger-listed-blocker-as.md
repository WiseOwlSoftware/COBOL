## Entry 4550 — 2026-12-08 22:13 PST — PB6943 filed: plan_wave treats a ledger-listed blocker as carried

Wave 20262398 planned campaign PB3160's group A (lead PB4693) behind PB4692 and PB4697. Neither was done. The dispatch
ledger listed both under worktree-wf_d6b27c63-7f5-1, and the planner counted them as carried. That branch did only
PB6925, and on its tip both notes are still `status: open`. The implementer merged train-20261208T224955Z and returned
BLOCKED without writing code (report w20262398a-PB4693). kb/Work PB6943 records the cause and the fix: count a blocker
as carried only when the carrier's tip shows it finished. This change files the note only.

