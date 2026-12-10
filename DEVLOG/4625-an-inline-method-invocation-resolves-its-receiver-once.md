## Entry 4625 — 2026-12-10 08:03 PST — An inline method invocation resolves its receiver once (PB6378); The 2002 and 2014 arms of the data-name-n screen state each clause's own subscript rule; PB6070: a LINE SEQUENTIAL file's RECORD IS VARYING maximum above every description bounds its READ

### An inline method invocation resolves its receiver once (PB6378)

Defect: `OoBinder.OoBindInlineInvocation` screened the first receiver for SR2's universal half (§2023:8.4.3.4.3 SR2) with a committing `ResolveSending`, then `OoBindByReceiver` resolved the same identifier again. A function-bearing subscript registers a pre-op per resolution (`StatementBinder.BindPositionTemporary`), so `OBJ OF T (FUNCTION PB6378IX) :: "GETNAME"` activated the function twice (§2023:14.6.4 evaluates an identifier once).

Re-probe on the base tree: two `IX` lines per invocation. Fix: the screen reads the diagnostic-free `Probe(dr0).Item`; `RefuseUniversalInlineReceiver` takes a `DataItem` (the chained-segment call passes `recv.Item`). Sweep: the INVOKE statement arm already probes then resolves once; the other `ResolveSending` sites in `OoBinder` each commit one resolution.

Golden: `conformance-suite/cases/8.4.3.4-Inline-method-invocation/pb6378_receiver_subscript_function_once` (accept 2002; before the fix its output had four `IX` lines, after two). The rule is not introduced by an edition of its own, so no new refusal program: the below-2002 refusal of inline invocation is the existing PB1430 family's. Row closed: none (`closes_rows: []`).

Tests: unit filter over the OO drift classes, 41 passed; `generate.py --check` GREEN.

### The 2002 and 2014 arms of the data-name-n screen state each clause's own subscript rule

PB6038. At `--std 2002` and `--std 2014` the screen (`DataBinder.ScreenDataNameShape`, COBOL2024) closed every subscripted clause operand with the uncited sentence "the operand shall not be subject to any OCCURS clauses", false for an OCCURS KEY operand and for every clause the 2002 text lets carry a subscript. `DataBinder.OperandSubscriptRule` now takes a rule per edition and `NotSubjectToOccurs` is deleted. Each caller (OCCURS KEY / DEPENDING ON / DYNAMIC CAPACITY, RENAMES, FILE STATUS, RECORD / ALTERNATE / RELATIVE KEY, key COLLATING SEQUENCE, LINAGE, SORT and MERGE file keys, PADDING, APPLY COMMIT, VALUE OF) passes its 2002 and 2014 sentence from the PB6984 table; every citation was re-run with `cite.py --check`. The 2002 arm of the screen now names §2002:5.1.3 instead of printing nothing. Where 2002 admits the subscript and the operand has no `SubscriptedClauseOperand` row (OCCURS DEPENDING ON, LINAGE, PADDING CHARACTER), the refusal quotes the clause's "may be qualified" rule and says no subscript is refused there and WiseOwl COBOL does not yet read one: PB5658 makes each a row.

Tests: nine rows added to `ClauseOperandSubscriptRuleTests` (87 conformance tests in the filtered run, 0 failed; 212 unit tests in the filtered run, 0 failed). Sibling sweep: `grep -rn NotSubjectToOccurs src tests docs` finds nothing; every `OperandSubscriptRule(` call site is rewritten.

### PB6070: a LINE SEQUENTIAL file's RECORD IS VARYING maximum above every description bounds its READ

Mechanism: `RecordArea.MaxRecordSize`, the bound of §2023:14.9.30.4 GR15's truncation, was the widest record description. For a
`RECORD IS VARYING ... TO integer-3` whose integer-3 exceeds every description (legal, §2023:13.18.43.3 SR4) a 100-column line
(FD 80, TO 120) came back `06` with 80 positions and the rest on the next READ. §2023:13.18.43.4 GR7 makes integer-3 the maximum of any
record of the file, so the line is one record. New `FileModel.RecordReadBound` widens the registered `recordMax` to integer-3 for that
case only (Format 3 keeps the descriptions, GR18; Format 1 cannot reach a line sequential file, COBOL2605).

Re-probe: item 1 reproduced (`FS=06 L=080`, then `FS=00`), fixed (`FS=00 L=100`). Item 2 (RELEASE of a short record in a fixed SD) and
item 3 (INTO over a fixed-form variable-length record) did not reproduce as defects: the first is §2023:14.9.40.4 GR16's own case and
unobservable (`RETURN INTO` and `GIVING` give the same padded record), the second is a structural group move whose source is the
record area (§2023:8.5.1.12.1). Both are recorded in the note, DISCHARGED.

Goldens: `14.9.30-READ/pb6070_line_sequential_varying_max_above_descriptions` (accept 2023) and
`pb6070_line_sequential_varying_refused_below_2023`; `status-reads/2023.json` re-recorded for the new case.

Review round 1: the REWRITE of such a record wrote spaces over the positions past the description, because the program's record
area ends at the description and the runtime space-filled the image to the DEPENDING length. The positions belong to the record area
(§2023:13.18.43.4 GR2), and the connector holds them as the current record's tail: `RecordArea.WithAreaTail` writes them back in every
REWRITE (line and record sequential, relative, indexed). The record sequential and relative REWRITE had the same defect before PB6070
(control on main: columns 111-120 lost). Goldens `14.9.35-REWRITE/pb6070_rewrite_line_sequential_past_description` and
`pb6070_rewrite_record_relative_past_description`.

