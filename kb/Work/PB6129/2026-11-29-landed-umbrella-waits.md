# PB6129: landed by wave 20262200 group D (the third empty dispatch of PB2119)

Wave 20262200 group D dispatched PB2119 alone a third time. Re-probe on base 4c9dbe7e4b:
`python scripts/spec/work.py next --cluster PB1754` listed PB2119 ready, waiting on nothing. Instead of a third empty
return, the group fixed the root here.

**The rule.** A campaign's lead note that its own `cluster` list does not name is the campaign's UMBRELLA: the campaign
never plans it, its work is its members, and it lands when its last member lands. `work.waiting_on` now holds it on
`cluster <id>: N open member(s)` while its campaign has open members (`work.open_led`). Two cases can never hold the lead,
because each would deadlock:

- a lead that names itself is a working member of its own campaign (PB2108, PB3353, the planner fixture's PB901),
  ordered there by `blocked_by`;
- a member the lead blocks (PB5450 leads PB5451, which it blocks), or a sibling, a member the lead's own `cluster`
  names (PB1320 and PB1321 each name the other).

**Measured on 4c9dbe7e4b** (scratch `E:\COBOL-coord\scratch\w20262200d\measure4.py`, `measure5.py`):

- The fix lane's population (`work.actionable`) is unchanged: 53 notes before and after. Every open umbrella has no harm
  flag that the fix lane works.
- Of the campaigns, PB1754 loses one ready note, PB2119. The other changes are inside old landed or retired campaigns,
  where nested umbrellas (PB3015, PB1056 and others) are now held.
- The held-by graph (open `blocked_by` plus `open_led`) has 0 cycles among open notes.
- `work.py blocked` went from 100 notes to 143.

**Sites:**
- `scripts/spec/work.py` (`open_led`, `waiting_on`, `cluster_order` docstring, the PB3389 comment block)
- `scripts/selftests/spec/work/test_work.py` (`case_14_whether_a_note_waits_is_derived_from_its_blockers`)
- `docs/rearchitecture/DESIGN-orchestrator-loop.md` (the campaign Selection paragraph)
