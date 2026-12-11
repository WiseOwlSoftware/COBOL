## PB6488 S3: STRING, UNSTRING, SORT, MERGE, INSPECT and EVALUATE's WHEN phrase cite the 2002 and 2014 clause

Slice S3 of the PB6488 sweep (`kb/Work/PB6488/2026-12-10-ratchet-exact-and-slices.md`): the 84 two-arm `EditionInfo.Cite`/`CiteRule` calls of
`StringUnstringBinder`, `SortMergePhraseBinder`, `SortBinder`, `InspectBinder`, `WhenPhraseBinder` and `SortKeyAdmission` now name their `y2002:` and
`y2014:` arms; the ratchet's baseline falls from 512 to 428. The dispatch named `StatementValidation.cs`, which S2 had finished (no two-arm call is left
in it), so the group's work was the next slice the note's own retry directive names.

**Re-probe.** Before the change `--std 2002` and `--std 2014` told a STRING, UNSTRING, SORT, MERGE, INSPECT or EVALUATE refusal the 2023 rule number
(`ISO §2023:14.9.43.3 SR4` for a reference-modified STRING receiver at --std 2002); after it each message cites its own edition's clause.

**Mechanism.** Each call got its edition arms, every locator through `cite.py --check` in its own edition. The clause maps differ by verb (STRING loses SR3
at 2002 and shifts SR4 to SR8 down by one; SORT's declarative rule is SR1 at 2002 and 2014 against SR3 at 2023; MERGE's SRn agree; key sub-rule b) differs
at both editions so the OCCURS sentence is f) alone, and d) at 2002 is one sentence about variable-length data items). A rule an edition lacks (STRING SR11,
UNSTRING SR10) is `CiteRuleFrom2014`. Plain-text 2023 citations the two-arm scan cannot count (SORT's table-form SR13/SR14a/SR14e/SR15 messages, the
table-sort key clause, the index-data-item rule in the key screen, UNSTRING's receiver sentence and constant-name rule) were fixed in the same files.
The class sentence of the key rule drops "message-tag" at 2002 and 2014, which lack that class.

**Goldens.** 26 refusals at --std 2002 (`pb6488-s3-*-2002`), 19 the 2002 twin of an existing refusal and 7 new programs (STRING INTO a reference-modified or
JUSTIFIED receiver, UNSTRING numeric sender, ALL-figurative delimiter, DELIMITER IN without DELIMITED BY, EVALUATE object count and NOT ANY), each expecting its
own edition's clause. Eight shared expectations in `conformance-suite/wiseowl/diagnostics` were cut before the edition-bound designator;
`SortMergeRecordSizeTests` and `StringUnstringOperandScreenTests` name each edition's clause.

**Verdicts.** `dotnet test` Conformance whole: Failed 0 after fixes (30818 tests; the first run showed 24 tests naming the 2023 clause at 2002, all updated);
RepoDrift 343 passed; Unit 46252 passed; `audit_code_citations.py --check` 0 findings; `rule_chains.py --check` GREEN.

**Not done, seen.** `ChoiceIndicators.ForPhrasePair` takes a bare 2023 subclause; INSPECT refuses a zero-length literal at --std 2014 under a rule only 2023 prints.
