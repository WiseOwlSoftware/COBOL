# PB6984: the determination, as the refuter amended it (2026-12-10, wave 20262446 group B)

The adjudication read the 2002, 2014 and 2023 transcriptions (`E:/COBOL-coord/scratch/pb6984/VERDICT.md`, 93 citations) and a
refuter read it against the same texts (`REFUTE.md`, 39 citations). This file records the answer with the refuter's four
amendments applied. Every citation below was re-run on this branch with `python scripts/spec/cite.py --check`; the inputs and the
verdict lines are `E:/COBOL-coord/scratch/acct1-pre/w20262446/w20262446b/determination-checks.tsv` and `.out` (all OK).

## The answer, per edition

**2002, 2014 and 2023 each admit a subscript on a clause's data-name-n by default, and the clause's own rule decides.**
None of the three refuses as a whole, and none admits everywhere.

- The operand table defines the term: "User-defined word, including qualification and subscription if needed"
  (§2002:5.1.3); "User-defined word, including qualification and subscripting if needed" (§2023:5.2.4). The 2023 NOTE takes
  out reference modification alone: "When the term data-name-n is used in a general format or syntax rule, then
  reference-modification is not permitted, while it is permitted when the term identifier-n is used" (§2023:5.2.4).
- 2014 states the default outright: "wherever data-name-n appears in a general format, it may be subscripted, qualified, or
  both" and "Syntax rules have been added to specific syntactic structures to ensure that subscripting, qualification, or both
  shall not be used" (§2014:E.2, item 25).
- A table element reference shall be subscripted: "Each table element reference shall be subscripted except when such
  reference appears" (§2002:8.4.1.2.2 SR5, §2014:8.4.1.2.2 SR5, §2023:8.4.2.3.3 SR5), and a subscript needs an OCCURS: "If a
  subscript is specified, the data description entry describing qualified-data-name-1 or the conditional variable associated
  with qualified-condition-name-1 shall contain an OCCURS clause" (§2023:8.4.2.3.3 SR2).
- The 2023 reading that equated a general format's data-name-n with qualified-data-name and refused a subscript misread the text.
  §2023:8.4.2.2.2 Format 1 ("data-name-1 [ data-qualifier ] … [ file-report-qualifier ]") defines the construct named
  qualified-data-name for the formats that use it; nothing makes it the meaning of data-name-n in another format, and
  §2023:8.4.2.1 says "a user-defined name may be qualified, subscripted, or reference-modified as described in the following
  paragraphs". The same texts print rules that would be empty if data-name-n could not carry a subscript: "All subscripts of
  data-name-1 and data-name-2 shall be literals." (§2023:13.10.3 SR3) and "Data-name-2 shall be specified without the
  subscripting normally required." (§2023:13.18.38.3 SR5).
- A clause refuses a subscript when it says "shall not be subscripted", when it says "shall not be subject to any OCCURS
  clauses" or forbids an OCCURS-subject item (SR2 then leaves nothing a subscript could select), when it says "without the
  subscripting normally required", or when its operand must equal an operand that is itself refused.
- COBOL-85 is outside the question: its data-name "must not be reference-modified, subscripted, or qualified unless
  specifically permitted by the rules of the format" (§1985:III.2 p69).

No implementor latitude enters the scope, so the R13 precedence does not apply. The FORM of an admitted subscript is Wise Owl's
determination (docs/conformance/3/D-CLAUSE-SUBSCRIPT.md: integer literals), extended by this branch to the clauses it admits.

## Per clause (A admits, R refuses; the refuter's amendments marked)

| Clause operand | 2002 | 2014 | 2023 |
|---|---|---|---|
| ASSIGN USING data-name-1 | A: "Data-name-1 may be qualified." (§2002:12.3.4.2 SR8) | A: SR7 "Data-name-1 shall reference an alphanumeric data item and shall not be subordinate to the file description entry for file-name-1." (§2014:12.4.4.2 SR7) refuses none | A: the same words (§2023:12.4.5.2 SR7) |
| RECORD VARYING DEPENDING ON data-name-1 | A: "Data-name-1 shall describe an elementary unsigned integer in the working-storage, local-storage, or linkage section." (§2002:13.16.41.2 SR5) | A: same words (§2014:13.18.43.2 SR5) | A: same words (§2023:13.18.43.3 SR6) |
| FILE STATUS data-name-1 | A: "Data-name-1 may be qualified." (§2002:12.3.4.7.2 SR1) | R: "Data-name-1 shall not be subscripted." (§2014:12.4.4.7.2 SR1) | R: "Data-name-1 shall not be subject to any OCCURS clauses." (§2023:12.4.5.8.3 SR1) |
| RECORD KEY, ALTERNATE RECORD KEY, RELATIVE KEY | A: "Data-name-1 and data-name-2 may be qualified." (§2002:12.3.4.12.2 SR1; §2002:12.3.4.5.2 SR1; §2002:12.3.4.13.2 SR1 "Data-name-1 may be qualified.") | R: "shall not be subscripted" (§2014:12.4.4.11.2 SR1, §2014:12.4.4.5.2 SR1, §2014:12.4.4.12.2 SR1) | R: "shall not be subject to any OCCURS clauses" (§2023:12.4.5.12.3 SR1, §2023:12.4.5.6.3 SR1, §2023:12.4.5.13.3 SR1) |
| key-level COLLATING SEQUENCE OF data-name-1 | A: "Data-name-1 shall be a name specified as the data-name in an ALTERNATE RECORD KEY clause or in a RECORD KEY clause" (§2002:12.3.4.6.2 SR4) | R: "Data-name-1 and record-key-name-1 shall not be subscripted." (§2014:12.4.4.6.2 SR6) | R: same words (§2023:12.4.5.7.3 SR6) |
| CONTROL data-name-1 (and TYPE CH/CF, SUM RESET ON, which repeat it) | A: "Data-name-1 may be qualified." (§2002:13.16.15.2 SR3) | R: "Data-name-1 shall not be subscripted." (§2014:13.18.16.2 SR3) | R: "Data-name-1 shall not be subject to any OCCURS clauses." (§2023:13.18.16.3 SR3) |
| LINAGE data-name-1..4 | A: "Data-name-1, data-name-2, data-name-3, data-name-4 may be qualified and shall reference elementary unsigned numeric integer data items." (§2002:13.16.32.2 SR1) | R: "Data-name-1, data-name-2, data-name-3, and data-name-4 shall not be subscripted." (§2014:13.18.34.2 SR1) | R: "shall not be subject to any OCCURS clauses" (§2023:13.18.34.3 SR1) |
| OCCURS DEPENDING ON data-name-1 | A: "Data-name-1 and data-name-2 may be qualified." (§2002:13.16.36.2 SR2) | R: "Data-name-1 and data-name-2 shall not be subscripted." (§2014:13.18.38.2 SR2) | R: same words (§2023:13.18.38.3 SR2) |
| OCCURS KEY data-name-2 | R: "Data-name-2 shall be specified without the subscripting normally required." (§2002:13.16.36.2 SR5) | R (§2014:13.18.38.2 SR2) | R (§2023:13.18.38.3 SR2) |
| OCCURS DYNAMIC CAPACITY IN data-name-3 | n/a | R: "Data-name-3 shall not be subscripted." (§2014:13.18.38.2 SR31) | R: same words (§2023:13.18.38.3 SR31) |
| RENAMES data-name-2 / -3 | R: "Neither data-name-2 nor data-name-3 may have an OCCURS clause in its data description entry nor be subordinate to an item that has an OCCURS clause" (§2002:13.16.43.2 SR3) | R: "Data-name-2 and data-name-3 shall not be subscripted." (§2014:13.18.45.2 SR7) | R: same words (§2023:13.18.45.3 SR7) |
| PADDING CHARACTER data-name-1 | A: "Data-name-1 may be qualified." (§2002:12.3.4.10.2 SR2) | n/a (removed) | n/a |
| SUM addend data-name-1 | R: "If it is associated with an OCCURS clause, it shall be specified without the subscripting normally required." (§2002:13.16.52.2 SR3) | R (§2014:13.18.54.2 SR4) | R (§2023:13.18.54.3 SR4) |
| SAME AS data-name-1 | A: "Data-name-1 may be qualified." (§2002:13.16.47.2 SR1) | R: "Data-name-1 shall not be subscripted." (§2014:13.18.49.2 SR1) | R: "shall not be subject to any OCCURS clauses" (§2023:13.18.49.3 SR1) |
| constant entry LENGTH OF / BYTE-LENGTH OF | A: "Data-name-1 and data-name-2 may be qualified." (§2002:13.9.2 SR3) | A, literal subscripts: "All subscripts of data-name-1 and data-name-2 shall be literals." (§2014:13.10.2 SR3) | A, literal subscripts (§2023:13.10.3 SR3) |
| **REDEFINES data-name-2 (amended citation)** | R: "In this case, the reference to data-name-2 in the REDEFINES clause shall not be subscripted." (§2002:13.16.42.2 SR6) | R: same words (§2014:13.18.44.2 SR5) | R: same words (§2023:13.18.44.3 SR5) |
| **CURSOR data-name-1 and CRT STATUS data-name-2 (amended)** | A, except R in a program definition that contains nested programs | same | same |
| SORT / MERGE file-format keys | R: "None of the data items identified by key data-names may be described by an entry that either contains an OCCURS clause or is subordinate to an entry that contains an OCCURS clause." (§2002:14.8.36.2 SR6) | R: "Key data items shall not be subscripted." (§2014:14.9.36.2 SR6) | R: "Key data names shall not be subject to any OCCURS clauses." (§2023:14.9.40.3 SR6) |
| **SORT table-format key data-names (amended)** | A: no 2002 rule refuses (§2002:8.4.1.2.2 SR5's item d only exempts the key from mandatory subscripting) | R: "Key data items shall not be subscripted." (§2014:14.9.36.2 SR14) | R: "Key data names shall not be subscripted." (§2023:14.9.40.3 SR14) |
| SORT table-format data-name-2 (the table) | A: "Data-name-2 may be qualified and shall have an OCCURS clause in its data description entry." (§2002:14.8.36.2 SR13) | A: "Subscripting shall be specified in accordance with 8.4.1.2, Subscripts." (§2014:14.9.36.2 SR13) | A: "Subscripting shall be specified in accordance with 8.4.2.3, Subscripts." (§2023:14.9.40.3 SR13) |

**The CURSOR and CRT STATUS amendment.** "In a program definition, data-name-1 and data-name-2 shall be described with the
GLOBAL clause if the program definition contains one or more program definitions." (§2002:12.2.6.2 SR4, §2014:12.3.6.2 SR4,
§2023:12.3.7.3 SR4). GLOBAL is written only on a level-1 entry (§2023:13.18.27.3 SR1), and a level-01 entry cannot carry OCCURS:
the OCCURS clause "shall not be specified in a data description entry that" "Has a level-number of 01, 66, 77, or 88"
(§2023:13.18.38.3 SR1). So in a program that contains nested programs the operand is subject to no OCCURS and no subscript is legal.
Wise Owl COBOL declines the clause (the SCREEN module, COBOL1560, Annex A.4.2 item 25), so no code reads this cell today.

**The REDEFINES amendment.** The refusal is the clause's own OCCURS sentence above; §2023:8.4.2.3.3 SR5 item b only exempts the reference
from mandatory subscripting, and "Data-name-2 shall not be qualified." (§2023:13.18.44.3 SR6) restricts qualification only.

**The SORT table-key amendment.** §2002:8.4.1.2.2 SR5 opens "Each table element reference shall be subscripted except when such
reference appears", so item d says a key need not be subscripted, not that it shall not be; the refusal first appears at 2014.

## What the code does with it (kb/Work PB6993)

`SubscriptedClauseOperand` holds one row per operand the binder admits a subscript on in some edition, one cell per edition, each
citing the rule above; `EditionInfo.SubscriptedClauseOperands` (2002 alone) is deleted. PB6993 wires the rows PB5602 had (FILE
STATUS, the three keys and their SOURCE operands, key-level COLLATING SEQUENCE, CONTROL and its twins, the READ/START KEY phrase)
and the two this determination admits at 2014 and 2023 (ASSIGN USING, RECORD DEPENDING ON). The remaining 2002 admissions (LINAGE,
OCCURS DEPENDING ON, PADDING CHARACTER, SAME AS, the 2002 SORT table key) are PB5658's: each becomes a row. The 2002 and 2014
refusal sentences are PB6038's. Both notes are unblocked.

## Out of scope (not decided)

Statement operands other than the READ/START key (SEND and RECEIVE, kb/Work PB4118) were not read against the default.
