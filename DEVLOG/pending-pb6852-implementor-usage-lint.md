## The portability lint refuses an implementor usage (COMP-1 to COMP-5)

kb/Work PB6852. The 85 portability lint judged DISPLAY operands, storage and collating reads, but not the USAGE a data
description writes, so a test using `COMP-3` or `COMP-2` was cleared into the 85 suite whenever its DISPLAYs were portable,
though §1985:VI.5.14.2/VI.5.14.3 SR3, SR4 give BINARY, COMPUTATIONAL, COMP, DISPLAY, INDEX and PACKED-DECIMAL and no other usage.

Re-probe: `generate.py --check` on main was GREEN; with the new arm it refused 6 lines in 3 tests (pb1023_write_advancing_count
COMP-3, l1_random_unseeded_first_reference COMP-2, pb3538_unbounded_operand_products COMP-5). The other four tests the note
names (pb430, pb5782, pb970, pb190) were already restored by the PB6843 storage sweep.

Fix: `_Entry.implementor_usage` (set in `_entry` from the clause words with the name-slot operands removed, one reader of the
entry's usage) and `cobol_source.usage_issues`, called in `generate.py` beside `storage_issues`. The three tests carry
`portable: unverified`; the baseline drops the two 85 entries; the measured causes of pb1023 and pb430 become
`non-portable-test` (their compile stops on COMP-3, not on the rules cited); the points of the two 85 tests re-recorded.
Self-test `case_implementor_usages_are_refused` (seven words, group, the 1985 usages, name slot, line). Design section 3.3
names the arm. Not added: an edition-aware check of 2002+ usages (FLOAT-*, NATIONAL) at 85, since no 85-accepted test uses
one. Targeted: cobol_source self-test GREEN; `generate.py --check` GREEN, 11635 tests, 2395 in the suites.
