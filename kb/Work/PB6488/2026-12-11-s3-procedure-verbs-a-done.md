# PB6488: slice S3 (procedure verbs A: STRING, UNSTRING, SORT, MERGE, INSPECT, EVALUATE's WHEN phrase) is done (2026-12-11, account 1)

This file stands beside the note (CLAUDE.md rule 8). Kind: decision. The note stays open: S4 to S7 have not started.

**Count.** `TwoArmCiteRatchetDriftTests.Baseline` 512 to **428**: the 84 two-arm calls of `StringUnstringBinder.cs` (32), `SortMergePhraseBinder.cs` (19),
`SortBinder.cs` (10), `InspectBinder.cs` (9), `WhenPhraseBinder.cs` (8) and `SortKeyAdmission.cs` (6) each carry their 2002 and 2014 arms now
(`StatementValidation.cs`, the file the dispatch named, was S2's and holds none). 17 STRING/UNSTRING chain calls
(`CiteRuleByChain`) take `y2002:`/`y2014:` too, which the lineage cannot yet supply.

**Clause maps (each locator checked with `scripts/spec/cite.py --check` in its own edition).**
- STRING 2023 §14.9.43.3 SRn is §2014:14.9.39.2 SRn for every n; at §2002:14.8.39.2 the zero-length-literal rule (SR3) does not exist, so
  SR4 to SR8 are SR3 to SR7, and a zero-length delimiter is the literal's own rule §2002:8.3.1.2.1.2 SR1 ("greater than zero").
- UNSTRING §2023:14.9.48.3 SRn is §2014:14.9.44.2 SRn and §2002:14.8.44.2 SRn for n up to 9; SR10 (variable-length group) is 2014's only.
- SORT: §2023:14.9.40.3 SR1/SR2 (alphabet-names) are SR2/SR3 and SR3 (declarative) is SR1 in §2014:14.9.36.2 and §2002:14.8.36.2; SR4 and up agree.
  MERGE: every SRn agrees (§2014:14.9.23.2, §2002:14.8.23.2) but SR1 is the declaratives rule in its older words.
  Key sub-rules: b) differs at both editions ("may be qualified", "shall not be subscripted"), so the OCCURS sentence is f) alone; d) at 2002 is
  "shall not be variable-length data items" (an occurs-depending group is §2002:13.16.36.3 GR8's variable-length data item).
- INSPECT §2023:14.9.22 is §2014:14.9.21 and §2002:14.8.21, SRn agree; EVALUATE §2023:14.9.13 is §2014:14.9.12 and §2002:14.8.12 (Table 15 is "table 16",
  and the table rule is SR10 at 2014, SR9 at 2002 because 2002 has no variable-length-group rule); function-identifier receiving is §2014:8.4.2.2.2 SR1
  and §2002:8.4.2.2.2 SR1 (§2023:8.4.3.2.3 SR1).
- A rule an edition lacks (STRING SR11, UNSTRING SR10, the variable-length group of §2014:8.5.1.9) is `CiteRuleFrom2014`, the existing idiom.

**Fixed in the same files (plain-text 2023 citations a two-arm scan cannot count).** `SortBinder.cs`: the SORT table-form SR13/SR14a/SR14e/SR15 messages and the
neither-file-nor-table message; `SortKeyAdmission.cs`: the table-sort clause (SR14), the class sentence at 2002 and 2014 (no message-tag), the d) sentence at 2002,
the index-data-item rule (§2002:13.16.58.2 SR9, §2014:13.18.60.2 SR10), the variable-length-group clause; `StringUnstringBinder.cs`: UNSTRING's receiver sentence
(now `UnstringReceiverSr4(categoryClause, rule)`), the constant-name rule, the symbolic-character rule.

**Existing tests that named the 2023 clause at 2002/2014 changed:** eight `wiseowl/diagnostics` expectations are cut before the edition-bound designator
(`l1c18-merge-collating-*`, `l1c29-sort-collating-*`, `inspect-kof-replacing`, `pb1173-sort-file-key-variable-group`, `pb846-sort-table-no-key-anywhere`);
`SortMergeRecordSizeTests` (2002) and `StringUnstringOperandScreenTests` name each edition's clause.

**Proof.** 26 refusals at --std 2002 (`pb6488-s3-*-2002`), each expecting this edition's own clause: 19 are the 2002 twins of existing refusals, 7 new programs.

**Not in S3, seen.**
- `ChoiceIndicators.AlphabetPair`/`ForPhrasePair` (the repeated FOR phrase of COLLATING SEQUENCE) takes a bare 2023 subclause (`SortMergePhraseBinder.SortCollatingClauses().Format`).
- At --std 2014 INSPECT refuses a zero-length literal (COBOL1757) though §2014:14.9.21.2 SR3 has no such rule (it is §2023:14.9.22.3 SR3's); the 2014 message now says so.
- `SortBinder` passes `ISO §2023:13.18.27.3 SR3` (the GLOBAL clause) as `ResolveRecordName`'s `containedRule` for RELEASE at every edition.
