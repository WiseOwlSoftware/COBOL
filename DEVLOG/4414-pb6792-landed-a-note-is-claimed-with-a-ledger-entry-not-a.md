## Entry 4414 — 2026-12-05 06:27 PST — PB6792 landed: a note is claimed with a ledger entry, not a mail

`owner.py --claim PB#### --reason "<why>"` records a claim as a dispatch-ledger entry. The other account's planner holds
the claimed notes, naming the claimant and the reason, and its renderer refuses a group on them. The claimant's own
planner and renderer pass the claim by. It ends as a dispatch does: when its notes land, when it is released, or after
seven days.

