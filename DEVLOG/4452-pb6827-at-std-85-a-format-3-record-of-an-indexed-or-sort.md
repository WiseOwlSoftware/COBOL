## Entry 4452 — 2026-12-06 12:25 PST — PB6827: at --std 85 a format 3 record of an indexed or sort-merge file is released no shorter than its key minimum; A NOTE printed after a table is a unit of its own; REDEFINES Tier A compares the representation of the shared characters (PB6836); The gate names a post-build step killed from outside, and the filter-population self-test asks each question once

### PB6827: at --std 85 a format 3 record of an indexed or sort-merge file is released no shorter than its key minimum

Re-probe (probes a2.cob and a3.cob of the 1985 re-read, on main before the change): `RECORD CONTAINS 57 TO 60` over an
`OCCURS 1 TO 10 DEPENDING ON N` record accepted a key at 20..24 (x = 57, §1985:VII.3.8.4 GR15 sizes the table at its maximum,
kb/Work PB5731) while the connector wrote the record at N = 1 as 12 characters, so distinct prime keys collided (22), a READ
answered 23, and a SORT input procedure ordered its records on spaces.

The branch first refused the entry by measuring x at the minimum occurrences. Review round 1 found that this silently overturned
PB5731 (its two accept-at-85 goldens were refused) and leaned on GR15's "may be different from the actual size" sentence, which
is about representation, not OCCURS DEPENDING. The fix now keeps PB5731's x and repairs the WRITE side: §1985:IX.4.9.4 GR11
keys the record by "the contents of the record keys" the program set (GR13), and 1985 has no size failure for a format 3
record ('44' is the RECORD IS VARYING clause's), so `FileModel.ReleaseFloor` sends a record shorter than x at x, with the
record area's content past its occurrences (D-WRT1), on the indexed WRITE and REWRITE and the RELEASE. Records already as long
as x and sequential and relative files are unchanged.

Witnesses, accepted at 85: prime key (WRITE 00 00, duplicate 22, READ, REWRITE, absent key 23), alternate keys (02 on a
duplicate AK, 22 on a duplicate AU through a USE procedure, READ by either key, 23), and a SORT RELEASE of an ODO record
sorted on a key past its 12 characters. PB5731's goldens accept again. COBOL9154 not used.

### A NOTE printed after a table is a unit of its own

`text_units.segment` kept a NOTE inside the unit it followed, but a table row takes none, so the 9 NOTEs printed after a table (1985 1, 2002 1 = §2002:9.2.7's colour-table NOTE, 2023 7) belonged to no unit and no disposition could decide them. The segmentation now makes each its own paragraph unit (and its continuation lines with it), labelled `p<n>` after every other paragraph of the clause. That numbering is deliberate: a first attempt that numbered it in place shifted 1985 III.2's later labels, which key minted row ids, and `inventory_view.py --check` went RED with 150 findings. Diffing the unit lists of all three editions before and after shows exactly 9 units added and none changed in label, digest or order. The three manifests and catalogs were regenerated; the 9 new entries are pending (1985 III.2 p331, 2002 9.2.7 p3, 2023 6.2.2 p3, 8.8.4.11.3 p6, 9.2.7 p3, 14.6.13.1.6 p5, 15.43.1 p4, 15.58.1 p5, 15.83.1 p3) and are decided by a later reader and refuter. `catalog_prose_holes.py` still counts the 2002 colour NOTE until its unit is decided (a pending unit is counted); 1985's lies outside the normative region and 2023 has no reader in that tool. Self-test case 22 pins the unit, its label and the unchanged NOTE-after-paragraph arm.

### REDEFINES Tier A compares the representation of the shared characters (PB6836)

Re-probe: `FA PIC 9(4)` under `FS PIC S9(4)` after `MOVE -3 TO FS` answered FA NUMERIC (0003) at --std 85 and 2023, while the same pair with a third `PIC X(4)` view answered NOT NUMERIC (000L). The class was Tier A (one typed long field) because CLR type and byte width matched; the pass never compared sign.

Fix: `ClassifyRedefinesClassesPass.SameCharacterRepresentation` joins the Tier A test. Members must agree on USAGE, byte form, digit count, sign presence and sign kind (LEADING/TRAILING, SEPARATE); otherwise the class is Tier B, one character backing. Sweep: the existing conditions compared only the unit (bit, national); USAGE, digit count and sign kind had the same gap and are covered. Scale and JUSTIFIED are deliberately not compared (scale is per view over shared digits; JUSTIFIED acts at the store). DESIGN-data-model.md section on Tier A updated.

Goldens: `g85_redef_sign_views` (85, §1985:VI.5.10.4 GR2 and §1985:VI.6.3.1.2) and `redef_sign_views` (2002-2023, GR-13.18.44.4-2): the pair and its X-view twin must answer alike (NOT NUMERIC, value -3), and `MOVE "0003"` makes both NUMERIC. No refusal test: the rule has no edition below 85 and no diagnostic.

Verification: Unit filter Redefine/AliasView/Overlay/StorageForm 133 passed; Conformance REDEFINES filter 364 passed; ConformanceSuiteTests 20547 passed, 0 failed; generate.py --check GREEN.

### The gate names a post-build step killed from outside, and the filter-population self-test asks each question once

PB6833. A gate (pb6830-unit-key, 2026-12-05) passed every population and died with no verdict after its post-build
`filter_population.py --self-test` ended with exit 143 at 2076 s.

Re-probe: `filter_population.py --self-test` made 22 `dotnet test --list-tests` discoveries, 9 of them distinct; 17 listed
the 30,000-test Conformance assembly (30-45 s at rest), 644.7 s in all.

Fixes. (1) `gate_host.killed_by_signal` / `killed_line`: a child that ended by a signal (negative code or 128+N) gets a verdict
line `=== POST-BUILD SELF-TESTS: KILLED by signal 15 after N s (exit 143) ...` in `Host.built_self_tests`, and the same for
an audit in `Host.audits`; the RED reason the record parses is unchanged. Golden: `scripts/selftests/gate/test_lanes.py`
`case_08`. (2) The sender was not found (the run's worktree was gone); the note lists what was ruled out. (3) `memoized`
makes the self-test ask each distinct command once: 9 discoveries, the same 8 cases ALL GREEN, 644.7 s to 182.0 s at rest.
No timeout was lengthened.

