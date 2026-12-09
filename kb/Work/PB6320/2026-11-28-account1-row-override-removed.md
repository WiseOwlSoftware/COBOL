## 2026-11-28 - the account1 row's Saturday override is removed: ~/.claude is account 1 again

**Decision (Claude, under the owner's delegation).** Commit 2b9688cd8e capped the `account1` row of
`scripts/orchestrator/model_rules.json` at 14.3 % from Saturday 2026-11-28 09:00 PST to Sunday 02:00 PST. Its premise
was that `~/.claude` was signed into account 2. On 2026-11-28 at about 13:57 PST the owner reported that this profile
has 15 % left and resets at 02:00 tomorrow, which is account 1's meter (anchor 85 %, Sunday 10:00 UTC reset). The owner
said: "There is 15% quota left, which resets at 02:00 tomorrow. Use remaining quota productively. Coordinate with session 2
so no work overlaps or blocks each other." The override is now wrong. It held account 1 at `stop-week` (85.03 % against
14.3 %) when the plan in force (PB5357, no borrowed days) allows day 7 of its own week, so it is deleted. The row
returns to the cap it had before (97). It would have expired on its own at 02:00.

Evidence, `python scripts/orchestrator/budget.py` under `~/.claude`:
- before: `account1: weekly ≈ 85.0 % of an allowance of 14.3 % (day 7) ... → stop-week until 2026-11-29T10:05:00+00:00`
- after: `account1: weekly ≈ 85.03 % of an allowance of 97.0 % (day 7); session ≈ 0.13 % → go`

PB6320's root defect still stands: the account is taken from the config dir's name, not from the login. This override
was a workaround for that defect, and it went stale without notice when the login changed back.

Coordination: account 2's loop keeps the PB1754/PB2119 fix lane, and account 1 runs R2 review batches (mailbox
`to-operator/20261128-140002-*`, acknowledged by the operator at 14:00:50).
