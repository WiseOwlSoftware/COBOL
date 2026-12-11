## Entry 4657 — 2026-12-11 00:16 PST — The owner reader matches a report to its own ledger group, not to its wave number

`Accounts.owner` named the lane of every ledger group of a report's wave number. A hand-dispatched report of account 2
(`w20262450b-PB6967`, a wave id invented by hand, no account field) therefore read as account 1's, because the ledger gives
wave 20262450 to account 1, and account 1's train lane took the branch. The ledger step now requires the report's slug
(`w<wave><letter>`) to be a group's slug and the report's lead to be among that group's notes. A report whose wave the ledger
holds but which no group matches is OWNER UNKNOWN, with the mismatch and the remedy in its `how`. `wave_lanes` is gone; the
group list replaces it. The owner self-test gained case 015 (right group, foreign lead, no group of the letter, wave in no
group) and its ledger helper carries notes. The module doc, DESIGN-orchestrator-loop.md section 2.1 and the survey help text
describe the new step. Callers of `owner()` (train, train_lane, prune_worktrees) read only the result, so none changed.

