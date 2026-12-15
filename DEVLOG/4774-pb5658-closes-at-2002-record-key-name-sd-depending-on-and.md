## Entry 4774 — 2026-12-14 19:32 PST — PB5658 closes at 2002 (record-key-name, SD DEPENDING ON) and PB6907's local function becomes a node

**PB5658 (binder, data-name-n subscripts at 2002).** The note's last two cells were the SEND/RECEIVE operands and the record-key-name at 2002. Re-probed on this branch:
a subscripted record-key-name (`READ IXF KEY IS RKN (1)` over `RECORD KEY IS RKN SOURCE IS K1 K2`) is refused COBOL2024 at 2002, 2014 and 2023, which is right (the
name is qualified only by its file-name, §2002:8.4.1.1.1 Format 6, and has no data description entry, so no OCCURS clause, which a subscript requires, §2002:8.4.1.2.2 SR2),
but the 2002 and 2014 refusals cited the 2023 clause numbers. `KeyedIoBinder.RecordKeyNameOf` now passes the reason through `CiteFrom2002`, each edition its own text
(the 2023 one unchanged). SEND and RECEIVE have no 2002 or 2014 cell: `cite.py --edition 2002/2014 --find "message-tag"` finds no clause, and the statements are refused by
the COBOL0900 gate below 2023. Goldens: `13.3.5@2002-SORT-MERGE-FILE-DESCRIPTION-ENTRY/pb5658_sd_depending_subscripted` (an SD's RECORD VARYING DEPENDING ON a
subscripted data-name, accepted at 2002, RELEASE and RETURN through input and output procedures, expected `05 09 AZZZW` / `03 09 CXX`) with its 1985 refusal
`pb5658_sd_depending_subscripted_85` (COBOL2024), and `14.8.29@2002-READ-STATEMENT/pb5658_read_record_key_name_subscripted` refused at 2002, 2014 and 2023 (COBOL2024).
Rows: 2002-FMT-13.3.4.1 and 2002-FMT-13.3.5.1 CONFORMS by a `record_verdicts` batch (rows changed 2, GAP 2548 to 2546). D-CLAUSE-SUBSCRIPT records the two cells and
the witnesses. The 2023 question for SEND/RECEIVE's data-name operands (a subscripted LENGTH or tag is refused, which PB6984's default would admit) is a lead, not this note.

**PB6907 item 1 (the emit tree's local function).** PB7003 landed, so the blocked retry was taken. New nodes: `LocalFunction`, `LocalFunctionDecl` and
`LocalFunctionCall`, built by `EmitBuilder.NewLocalFunction`, `LocalFunctionDecl` and `CallLocal`. The C# printer prints the declaration where it stands and the call by
name; the IL printer refuses both, as it refuses a closure environment. The checker's new rule B15: a local function is in scope in its whole block; its body is checked
with its own parameters, return and labels, reads only enclosing locals declared before it, and uses no `this` of a record struct; each call is held, at the end of the
body, to the definite assignment of every local the callee reads directly or through the local functions it calls. Planted defects B15 to B15e each print as C# Roslyn
refuses with the named error (CS0103, CS0165, CS0128, CS0841, CS0165); a sound sample prints as C# Roslyn compiles. `OoEmitter.EmitMethod` now declares `__MDispatch`
as a node and runs it by a call node; `DispatchEmitter.EmitUseMachinery` takes the method's body as `LocalUse` and places `__useActive`, `__RunUse` and `__IoCheck` as
nodes among the selectors' text; `LocalUseText` is deleted. `compare_oracle.py --conversion --families ObjectOrientedStatements,ProgramShell`: 413 cases CONVERTED, IL
and diagnostics unchanged; the only other differences are the five cases PB5658's goldens add. No emitted-C# snapshot was re-recorded. The report writer's and the EC
selectors' method-local forms are still text headers before node bodies; each can now be a `LocalFunctionDecl`, reported as a lead.

**Self-review.** Architecture: one node per concept, the doors shrink (no C# text for the three local functions); the IL refusal follows the `DisplayClassDecl`
precedent. Full code: the parameter printing shares `CSharpDeclPrinter.Parameter`; the B11 statement-expression rule admits a local call. Performance: the checker's
call closure is per body, not per statement. Duplication: `RunUseNode` has one overload per callee kind over the one `NonEmpty` rule.

**Tests.** Unit (Lowering.Tree, dispatch, OO, the unconverted ratchet): `Passed! - Failed: 0, Passed: 515`. Conformance (the suite and the keyed-I/O and SEND classes):
`Passed! - Failed: 0, Passed: 21361`. RepoDrift inventory: `Passed! - Failed: 0, Passed: 24`.

