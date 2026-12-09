## Entry 4481 — 2026-12-07 05:19 PST — The no-ON-SIZE-ERROR disposition is §1985:VI.6.4.2 p3, and AtMostOnce never composes a 1985 clause; The portability lint refuses an implementor usage (COMP-1 to COMP-5); 1985 witnesses: the status store and record roots of PB6752's fix, and a critical USING OPEN status on SORT and MERGE

### The no-ON-SIZE-ERROR disposition is §1985:VI.6.4.2 p3, and AtMostOnce never composes a 1985 clause

**PB6826.** Seventeen sites cited `§1985:VI.6.4.2 GR3` for the disposition when a statement has no ON SIZE ERROR phrase. `cite.py --check` places that text ("the values of the affected resultant identifiers are undefined ... control is transferred to the end of the arithmetic statement") in the third unnumbered paragraph, `p3`, and the with-phrase text ("remain unchanged") in `p2`. GR3 is the size-error definition (the result exceeds the resultant, ROUNDED first). Each site was corrected by its own text and re-checked: ArithmeticEmitter (3), DialectBehavior (a comment and the runtime citation string of the 7.71 conformance row), CobolSizeError (3), SizeErrorDispositionTests (2), ArithmeticEmittedShapeDriftTests, DESIGN.md, NUMERIC_DESIGN.md, and conformance-case comments (pb5484 to p3; g85_f04_03, g85_f04_04, g85_f04_05 to p2). Sites that cite GR3 for the definition (g85_bf12_05/06, 1985-GR-VI_6_4_2-3, g85_f04_05's "exceeds PIC 99") were right and stay. Sweep for GR1, GR2 and GR4: GR1 and GR2 sites cite their own text; no GR4 citation exists. DEVLOG entries and checked version-matrix records stay as written.

**PB6444.** `ChoiceIndicators.AtMostOnce` defaulted `clause1985` to null and then cited `§1985:{clause1985 ?? clause}`, the 2023 clause number under a 1985 designation, which no 1985 text holds (`PROGRAM-ID. P RECURSIVE RECURSIVE` at --std 85 printed `§1985:11.10.2`). The parameter is now required; null, written at each call, means COBOL-85 has no such clause and the message names `ISO §2023:<clause>` through `EditionInfo.Designated`. Callers changed: BinderDriver RECURSIVE, CallBinder (GOBACK RAISING, status phrase), SpecialNamesBinder (PREFIXED, DELIMITED), OptionsBinder (INITIALIZE), ChoiceIndicators.ForPhrasePair. FileControlBinder's FORMAT loop reads the count overload and passed a bare "13.18.24.2" as the format; it now passes the designated §2023 citation. INITIAL and COMMON keep §1985:X.3.1.2. The two-arm cite ratchet is unchanged at 681.

Tests: GobackGeneralFormatTests gained three at --std 85 (RECURSIVE and status-phrase messages cite ISO §2023 and no §1985 locator; INITIAL keeps §1985:X.3.1.2). Conformance filter (Goback, SizeErrorDisposition, DynamicLength) 190 passed; RepoDrift citation and ratchet 32 passed; Unit drift 24 passed; generate.py --check, audit_code_citations --check and rule_chains --check green.

### The portability lint refuses an implementor usage (COMP-1 to COMP-5)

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

### 1985 witnesses: the status store and record roots of PB6752's fix, and a critical USING OPEN status on SORT and MERGE

Two missing-witness notes, one root: conformance goldens at `--std 85`, no compiler change.

**PB6854.** The review of PB6752's train found two gaps in its goldens. (1) `pb6752-seq-write-rewrite-status` could not show a contained
statement's status reaching the container's FILE STATUS item: each WRITE or REWRITE followed an OPEN or READ that had set the item to 00 already, so
a store that never happened printed the same. The leg now sets the item to "ZZ" before every contained statement and adds a WRITE on a file
open INPUT (48, §1985:VII.1.3.5 GRL2.4g) and a REWRITE with no READ before it (43, GRL2.4c); its false header claim is true. (2) Five new
goldens: `pb6854-idx-key-in-non-global-record-85`, `pb6854-seq-larger-non-global-record-85`, `pb6854-seq-varying-depending-on-85`,
`pb6854-seq-linage-footing-operands-85`, `pb6854-seq-indirectly-contained-85`. Each was run under two mutations of
`DataBinder.GlobalOperandRoots`, built and restored: with the non-global record-roots line removed the first two crash (PlaceTable, exit 70) and the
other six goldens of the family still pass; with the else-arm's `ClauseOperandItems` line removed all eight crash, and the DEPENDING ON and
LINAGE goldens have no FILE STATUS clause so they crash on their own operand. The record-roots line matters only when a non-global 01 is the
record that describes the file's record area (the longest one: `SequentialIoEmitter.SentRecordImage` asks its Place), which is why the reviewer's probes
printed the same output. The doc comment on `GlobalOperandRoots` no longer says "below 2002".

**PB6767.** `pb6767-critical-using-open-terminates-85`: a SORT and a MERGE whose USING file is missing ('35'), each with and without a USE
procedure; expected from §1985:XI.4.4.4 GR9, §1985:XI.4.1.4 GR7 and D-SORT-IMPLICIT-TRANSFERS (a), (e): the USE runs once, the statement is
terminated, the status after it is '35', the GIVING file is untouched. Setting both USING-OPEN fatal cells of `SortEmitter.RuleFor` to Continue
turned it into a USE sequence 35, 47, 42 and a written GIVING file, so the golden pins the cells. The GIVING WRITE half is unreachable from 1985
source (the statuses that would fail it are refused at compile time or are host faults), so that cell stays with `SortTransferRuleDriftTests`.

Verified: `generate.py --check` GREEN, the conformance tests of the six new ids and PB6752's four passed (12 of 12), `coverage.py --edition 85
--record` re-recorded the points of the new tests.

