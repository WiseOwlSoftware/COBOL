## kb/Work PB6129: a campaign umbrella waits on its open members, so the planner stops dispatching PB2119 empty

Wave 20262200 group D was the third group made of PB2119 alone, after waves 20262147 D and 20262172 C. PB2119 is the
Delete program's umbrella. It names no site, and its 99 open members are worked under `-Cluster PB2119`. The re-probe on
base 4c9dbe7e4b, `python scripts/spec/work.py next --cluster PB1754`, still listed PB2119 ready, waiting on nothing,
because `work.waiting_on` read only `blocked_by` and status holds.

**Fix.** Instead of returning empty a third time, the group fixed the root, PB6129. `waiting_on`, the one reading of
"blocked" (PB3389), now also holds a campaign's UMBRELLA on `cluster <id>: N open member(s)` while the campaign has open
members. The new helper `work.open_led` decides it. An umbrella is a lead whose own `cluster` list does not name itself,
so its own campaign never plans it. A lead that names itself (PB2108, PB3353, the planner fixture's PB901) is a working
member of its campaign and is never held. The first draft held it, and test_planner.py went RED (3 of 220 cases failed).
Two kinds of member never hold a lead, because each would deadlock. One is a member the lead blocks (PB5450 to PB5451).
The other is a sibling the lead's own `cluster` names (PB1320 and PB1321 each name the other). The first measurement
without the sibling rule found such mutual pairs. `DESIGN-orchestrator-loop.md`'s campaign Selection paragraph now
states the rule.

**Measured** (`E:\COBOL-coord\scratch\w20262200d\measure4.py`, `measure5.py`):

- `work.actionable` is unchanged at 53 notes, so the fix lane's population did not move.
- PB1754 loses one ready note, PB2119. The other changes are nested umbrellas inside old landed campaigns.
- The held-by graph has 0 cycles.
- `work.py blocked` went from 100 notes to 143.

**Tests.** `test_work.py` case 14 gained 4 expectations: umbrella, self-member lead, blocked member, siblings, nested
umbrellas, and ready after the last member lands. A planted wrong value turned the case RED, which proves it ran.
`self_tests.py --only` over test_work, test_next_unit, test_pack, test_planner, test_ledger_state and test_gen_ledger
printed `=== SELF-TESTS: GREEN — 6 ran in 96s`. `work.py check` printed `5446 work items, all well-formed`.
