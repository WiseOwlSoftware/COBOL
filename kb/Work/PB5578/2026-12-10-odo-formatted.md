**2026-12-10, wave 20262453 group A: a record holding an OCCURS DEPENDING ON table is formatted; row `2002-GR-13.16.22.3-3` closes.**

Re-probe (the build of this tree before the change, `format_record_with_variable_table_unsupported` at `--std 2002`): COBOL7344, "holds a table whose size depends on a data item
or is dynamic". After: `python scripts/orchestrator/run_probe.py --std 2002` of the two new goldens prints the derived lines (`RECORD 1 RESTORED` ... , `EXPECT: MATCH`).

**Spec.** §2002:13.16.22.3 GR3: "Elementary data description entries of the selected record description entry are used to determine the data items to be formatted."
§2002:13.16.36.3 GR7: "The value of the data item referenced by data-name-1 represents the current number of occurrences of the subject of the entry." GR9 makes a program set the item
to the occurrences to be written before the WRITE. §2002:13.16.36.2 SR18: the item shall not lie between the table and the end of the record description entry, so
inside the entry it is in front of the table, and it may lie outside the entry.

**Mechanism.** One plan, at the table's maximum, whose steps are the occurrences in order (`RecordPlans.Of`). The size of the record alone says which of them it holds, on a WRITE, a REWRITE and a
READ alike (`docs/conformance/7/DOC-A.1-84.md` (h)): the translation reads no DEPENDING ON item, so the item may have any usage and stand in the record or outside it. Items of varying size are
parts of the plan (`RecordPart`, `docs/FILES_DESIGN.md`).

**Still open under this note:** `2002-GR-13.16.22.3-2` (GR2 c: a FORMAT file with no record description entry takes its items from the READ INTO or WRITE FROM operand;
refused COBOL7344; the WRITE form needs WRITE FILE, Annex A.4.13, PB5579).
