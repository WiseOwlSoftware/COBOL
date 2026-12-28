- **D-INS2 — a FORMAT 3 INSPECT whose counter is in the storage of identifier-1 or of a REPLACING operand (§2023:14.9.22.4
  GR13 with GR19, §2014:14.9.21.3 GR13 with GR19).** §2023:14.9.22.4 GR19: "A format 3 INSPECT statement is interpreted and executed as though two
  successive INSPECT statements specifying the same identifier-1 had been written". **Determination:** the
  statement runs as GR19 words it: item identification once, then the whole tallying statement (counters stored), then
  the whole replacing statement over identifier-1 and operand values as they stand when it starts. A counter inside
  identifier-1 therefore keeps its tallied value (`INSPECT G5 TALLYING G5T FOR ALL "A" REPLACING ALL "A" BY "B"` over
  `0AAA` gives `3BBB`), and a replacing operand that is the counter reads the counter's new value. Between the two halves the items are read again under the same condition as in D-INS1, whatever the order of the REPLACING operands and whatever checking of exceptions is on. GnuCOBOL 3.2 emits the two statements separately
  and gives the same lines. <!-- maintainers: Pinned by `conformance:cases/14.9.22-INSPECT/pb1907_inspect_format3_counter_overlap`, the order of the operands and the checking by `conformance:wiseowl/cases/14.9.22-INSPECT/inspect-counter-read-after-tallying`, and at 2002 by `conformance:wiseowl/cases/14.8.21@2002-INSPECT-STATEMENT/g2-inspect-tally-counter-overlap` (its F3A-F3C lines), and under two names of one external record by `conformance:wiseowl/cases/14.9.22-INSPECT/external-record-under-two-names` and `external-file-record-under-two-names`. -->
  **The length of an occurs-depending identifier-1** is part of that identification
  (§2023:14.6.4 step 6; the 2002 text words it for a variable-length data item), so from 2002 a TALLYING counter that is
  the DEPENDING ON item does not change the length the REPLACING half works over: where the item N is 3 and the table G begins with `ABA`, `INSPECT G TALLYING N FOR ALL "A" REPLACING CHARACTERS BY "Z"` raises N to 5 and replaces three characters (`ZZZ`, then what was above the count, which §2023:13.18.38.4 GR7 leaves undefined) <!-- maintainers: `conformance:cases/14.9.22-INSPECT/pb5119_format3_odo_length` -->. At `--std 85` GR17 fixes only the subscripting, so the
  second of the two successive statements takes the length at its own start and replaces five (`ZZZZZ`) <!-- maintainers: `pb5119_format3_odo_length_1985` -->.
  The same holds for EVERY form of identifier-1 whose identification reads the object: a reference-modified group with
  or without a length (an omitted length runs to the end of the group as identified, §2023:14.6.4 step 6 before step 7),
  the record above the group, a group of the table, and an element whose reference tests the §2023:13.18.38.4 GR7 bound
  (identified once, so a counter that takes the object past integer-2 raises no EC-BOUND-ODO at the write-back) <!-- maintainers: `pb5119_format3_odo_forms` and `pb5119_format3_odo_forms_1985` -->. STRING, UNSTRING, MOVE and SEARCH store into
  an operand's object correctly at every edition <!-- maintainers: `14.6.4-Item-identification/pb5119_odo_object_changed_by_statement` -->.
  A function-identifier operand of any phrase is identified once, before the first counter is stored (§2023:14.9.22.4 GR6) <!-- maintainers: `pb5184_replacing_function_once` -->.
