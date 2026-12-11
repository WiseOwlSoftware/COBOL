**2026-12-10, wave 20262453 group A: a record holding an OCCURS DEPENDING ON table is formatted; row `2002-GR-13.16.22.3-3` closes.**

Re-probe (the build of this tree before the change, `format_record_with_variable_table_unsupported` at `--std 2002`): COBOL7344, "holds a table whose size depends on a data item
or is dynamic". After: `python scripts/orchestrator/run_probe.py --std 2002` of the two new goldens prints the derived lines (`RECORD 1 RESTORED` ... , `EXPECT: MATCH`).

**Spec.** §2002:13.16.22.3 GR3: "Elementary data description entries of the selected record description entry are used to determine the data items to be formatted."
§2002:13.16.36.3 GR7: "The value of the data item referenced by data-name-1 represents the current number of occurrences of the subject of the entry." GR9 makes a program set the item
to the occurrences to be written before the WRITE. §2002:13.16.36.2 SR18: the item shall not lie between the table and the end of the record description entry, so
inside the entry it is in front of the table, and it may lie outside the entry.

**Mechanism.** One plan, planned at the table's maximum: `RecordPlans.Of` gives each step in an occurrence of an OCCURS DEPENDING ON table a `PlanGuard` (the occurrence, the item's
place and bounds), the bytes between a table's items take the guard of the occurrence they lie in (`RecordPlans.Guarded`), and `RecordFormat` asks the guard of every step
(`IsActive`): `ToExternal` writes the occurrences the item's value reaches, `Decode` restores them reading the item from the image it has restored, and ends the record area's record
at the last occurrence it holds (so the DEPENDING ON item of the RECORD clause receives the record's size). An item outside the entry is read by the WRITE through
`RecordPlan.OutsideCount` (the registration's lambda over the working-storage item), and a READ takes the occurrences the record's external length holds (`OutsideCountOf`).

**Decision recorded (CLAUDE.md rule 3), debt that stays COBOL7344, named by `RecordPlans.UnplannableReason`:** a dynamic-length item or a dynamic-capacity table in the entry
(§2023:8.5.1.9 forbids the table in the file section, §2023:8.5.1.10 the item's place is the implementor's: rows GR-13.18.24.4-2/-3 stay DOCUMENTED-NON-SUPPORT); an OCCURS DEPENDING ON
item outside the entry that is not in the working-storage section (the registration cannot see local-storage or linkage), or in another record of the file; an item of a usage the
translation reads no value from (national, floating-point); a table holding usage bit items. Each shape is a legal source today; a successor that needs one lifts its line of
`UnplannableReason` and adds the arm.

**Still open under this note:** `2002-GR-13.16.22.3-2` (GR2 c: a FORMAT file with no record description entry takes its items from the READ INTO or WRITE FROM operand;
refused COBOL7344; the WRITE form needs WRITE FILE, Annex A.4.13, PB5579).
