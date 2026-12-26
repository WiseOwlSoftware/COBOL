# DESIGN - the VALIDATE facility (data validation, input distribution, error indication)

> **Status: DESIGN, APPROVED BY THE CODEBASE OWNER (Claude, CLAUDE.md "Ownership"); S1 to S5 BUILT; Annex A.4.14 claimed (`docs/conformance/5/A.4.14.md`).**
> The VALIDATE statement runs (`ValidateBinder`, `ValidateEmitter`) with all five stages; COBOL7363 is the guard where it reaches no storage
> for an operand part, and no known program draws it (`docs/conformance/4/VALIDATE.md`). COBOL1580, COBOL1708 and COBOL1710 are retired.
> Work register: kb/Work (the 2002 rows) with the 2023 rows of the same clauses.

## 1. Why the decline ends

`python scripts/spec/cite.py --check "§2002:3.1" "An implementation may optionally provide the elements specified in Annex A, Communications facility."`
(verdict OK) shows the one optional element of 2002 is Annex A, the communication facility. `"§2002:3.1.1" "An implementation
shall accept the syntax and provide the functionality for all standard language elements required by this International
Standard"` (OK) makes VALIDATE, its statement (§2002:14.8.46) and its data-description clauses required at `--std 2002`. The
decline rested on §2023:A.4.1's optional-module licence, which 2002 does not have (PB5574 decision 1: a 2002 rule is judged
on the 2002 text).

**Decision (this design, owner-delegated): the facility is IMPLEMENTED at every edition that has it (2002, 2014,
2023) and claimed in `docs/CONFORMANCE.md` section 5 as such.** A per-edition split (working at 2002, declined at 2023) would
keep two answers to one construct in the compiler for the sake of a licence the user never asked us to use; 2023
marks the facility obsolete (Table 13 NOTE), which is an obsolescence warning (COBOL0903) the version matrix carries,
not a reason to decline; where the 2023 clause text differs from 2002's (NONE in DEFAULT, message-tag) the edition's own
text rules at its own `--std` (S1 to S5 read each clause at both). The facility's change sets therefore deleted `DeclinedFacilityBinder` (S1, replaced by `ValidateBinder`), COBOL1580 and
COBOL1710 (S1), and the decline pass `DeclinedFacilityPass` with COBOL1708 (S5: its negative goldens became positive goldens), and
`docs/conformance/` claims module A.4.14. No shim keeps the old codes alive (CLAUDE.md rule 4).

## 2. Shape: expand at BIND time, as INITIALIZE does

`BoundInitialize` (`Binding/Bound/BoundInitialize.cs`) is the model: the binder expands the statement into a flat series of
per-element actions that the emitter renders through the ONE MOVE path. VALIDATE gets the same shape:

- `BoundValidate(Place Written, IReadOnlyList<ValidateStep> Steps)` - one node per identifier-1, in source order in a
  `BoundImplicitSeries` (§2002:14.8.46.3 GR3: a separate implicit VALIDATE per identifier; a declarative that RESUMEs NEXT STATEMENT
  continues at the next one). A step is a `ValidateElement`, a `ValidateLoop` over one table dimension, or a `ValidateGroup`: a group
  that is an element of its own (a DESTINATION, CLASS or content-validation entry) holding its subordinates' steps, so each stage orders the group
  against them by its own rule (stages one and two: the group first, definition order; stages three and four: every subordinate first, GR6c, GR6d)
  through the emitter's `GroupOrder`. A group with no stage of its own is no step; its subordinates' steps stand in its place.
- Four types bind the facility. `ValidationClauseScope` holds the entries the clauses describe and the VARYING counters a clause can name;
  `ValidationClauseScreen` asks each clause's syntax rules once, before any statement binds; `ValidateBinder` binds one statement over what they
  resolved; `ValidateChecks` makes the format test and the class tests of one element, and reads no state of the compilation.
- The plan is built by `ValidateBinder` (`Binding/Procedure/Verbs/ValidateBinder.cs`) walking the operand's elements (GR2: the
  operand and every subordinate item except class index, object and pointer) in DEFINITION ORDER over a `PlaceCursor`. Each element
  becomes a `ValidateElement` carrying its `Place`, and the clauses
  that apply to each of the five stages (GR4), already bound (S1: the format test; S2: the DEFAULT recipe and the DESTINATION moves): the PICTURE/USAGE/SIGN format check, the DEFAULT recipe
  (§2002:13.16.16), the DESTINATION receivers, the CLASS test and the 88-level VALID/INVALID entries, the INVALID WHEN
  conditions (several fold into one OR, GR6d), PRESENT WHEN (§2002:13.16.39), and the VALIDATE-STATUS items whose FOR
  names the element (§2002:13.16.60, in data-division order, GR6e).
- An OCCURS dimension is a `ValidateLoop` (as `InitializeLoop`; S1) over the table's CURRENT count (`OccurrenceCounts.Current`: the
  fixed count, the DEPENDING item's value, a dynamic table's capacity). GR7c fixes the count at the format stage "for this and all
  subsequent stages", because a DESTINATION move (stage two) or a function a condition activates can change the DEPENDING item.
  An OCCURS DEPENDING table is the trailing storage of its record and lies in no other table (§2023:13.18.38.3 SR1 b, SR22), so
  identifier-1 holds at most one and stage one meets it at most once. The binder holds its count in a temporary of the DEPENDING item's
  description (`ValidateBinder.HoldCounts`): filled as the statement begins (`BoundValidate.Counts`), so a reference made before stage
  one meets the table reads a held value, and again by stage one where its walk meets the table (`ValidateLoop.Hold`; never ahead of it:
  a table under an absent PRESENT WHEN subject is not met). A DEPENDING item that is an element of the operand is read there as a
  condition reads it, its default where stage one established one (§2023:13.18.17.4 GR1). While the statement is bound,
  `PlaceBuilder.HoldingCounts` makes every place read the hold for the table's clause: the loop's count, every group operand the table
  lies in (each read at its current length, §2023:13.18.38.4 GR8, through `PlaceBuilder.AsOperand` where the walk reaches the group
  through a cursor), every condition's reference, and every temporary made of such a group (`ValidateBinder.TempOf`). A dynamic
  table's capacity is held by the emitter where stage one meets the table, one statement-local for a table outside every loop and a
  `List<long>` read back by a cursor, in walk order, for one nested in another table; every later stage reads the held count. A fixed
  count is held by none.
  GR8: identifier-1 in a record of a RECORD VARYING ... DEPENDING file (`BoundValidate.VaryingRecordFile`) is processed as though filled with
  spaces beyond the DEPENDING item's length; the emitter saves the record's image, stores it filled (`CobolFile.FilledBeyond`, the one
  short-record fill) for stages one to four, and stores the saved image back before stage five, before a raise of EC-VALIDATE-VARYING and at
  the statement's end (GR5: the statement changes no content). A VARYING counter (§2002:13.16.62) is a `ValidateCounter` of its table's
  `ValidateLoop`: identified per declaration (`ValidateVaryingModel`, a `VaryingCounterModel` beside report writer's, named through the
  one counter scope `ReferenceResolver.ReportSite`), declared by each stage's loop and set at the start of each occurrence, FROM for
  the first and BY added after (§2023:13.18.64.4 GR3), before the default values that read it (`ValidateLoop.Establishes`). Such a default
  depends on the occurrence, so it is held in a grid with one cell per occurrence of every table the element lies in
  (`CompilerTemps.CreateGrid`, `ValidateBinder.HeldDefault`; a dynamic-capacity table's dimension is a dynamic-capacity table of the grid,
  whose capacity grows as stage one stores a cell, `conformance:cases/13.18.17-DEFAULT/pb7235-default-dynamic-capacity-occurrence`) and assigned by stage one to the cell of each occurrence it processes
  (§2023:13.18.17.4 GR1); every later reference, the element's own stages and a condition's reference to any occurrence alike, reads the
  cell of the occurrence it names (`ValidateBinder.HeldAt`), and a stage-two move into the identifier's storage changes no default. The value lands
  through `VaryingCounters.Integer` (the runtime's one noninteger test, shared with report writer's EC-REPORT-VARYING); a noninteger
  value raises EC-VALIDATE-VARYING and jumps to the statement's end (GR6). A table identifier-1 is one occurrence of (GR7 a) whose entry
  writes the clause is a `ValidatePinned` step: each stage sets its counters for occurrences 1 through the one identifier-1's subscript
  names, then processes the steps below once (docs/conformance/4/VALIDATE.md records the choice).
- A REDEFINES entry is an element like any other (§2002:13.16.42.3 GR3: "each definition is used by the VALIDATE statement
  independently of the others"); PRESENT WHEN (S4, built) selects among them: an element whose entry writes the clause is a
  `ValidatePresent` step holding its own steps and its subordinates', so condition-2 decides for the whole subtree (§2023:13.18.41.4 GR5 b).
  Stage one evaluates condition-2, per occurrence, and records the answer (a `bool` outside every loop, a `List<bool>` read back by a cursor
  inside one); every later stage reads the record, so a function condition-2 activates runs once and stage two's moves cannot change the
  selection. Condition-2 is bound per statement through `BindWhen`, so it reads the default values of section 4a (Annex D.22.8.2's `IN-TYPE`
  with `DEFAULT 1` selects its format by the default). `MemberCursor.Child` is null for a non-canonical view of a Tier-B class
  (INITIALIZE skips a redefinition), so `ValidateBinder.ChildCursor` builds that view's place as a reference to it is built,
  `PlaceBuilder.PlaceForItem` at the occurrence numbers of the tables above it.
- The occurrence numbers of identifier-1 (the key a VARYING counter, a VALIDATE-STATUS indicator and a per-occurrence default are
  addressed by, §2023:14.9.50.4 GR7 a) are `PlaceCursor.OccurrencePositions`: a structural path's table segments, or for a Tier-B window
  (a BASED, EXTERNAL or REDEFINES record) the numbers the window carries (`RedefViewPlace.Occurrences`), which its byte offset folds away
  (`conformance:cases/14.9.50-VALIDATE/pb7235-validate-view-occurrence`).
- An element or operand whose storage no cursor reaches is refused by name, COBOL7363, never validated in part. No known program reaches
  one of these guards (`ValidateBinder.Unbuilt`): each stands where the place model answers null, so a storage form added later is refused
  rather than validated in part.
- No C# text in the bound node. The emitter (`Lowering/Verbs/ValidateEmitter.cs`) renders the
  plan; the five stage loops run over ALL elements before the next stage (GR4), so the emitter lays the stages out as five
  passes over the same element list, never one pass per element.

## 3. The internal indicator (GR5)

One small state per element: `NotProcessed | Valid | InvalidFormat | InvalidContent | InvalidRelation`,
assigned `Valid` at statement start and `NotProcessed` for an element skipped (PRESENT WHEN false, an ODO occurrence past
the count). It is set only from `Valid` (the NOTE of GR5: it never changes from one invalid kind to another). A group is
invalid on format if a subordinate is; invalid on content or relation if a subordinate is or its own indicator says so
(GR6e). It is one `int` statement-local per element (`ValidateEmitter`), each kind one bit (`InvalidOnFormat` 1, `InvalidOnContent` 2,
`ind |= kind`): the occurrences of a table's loop share one, which then records the kinds ANY occurrence took, all stage five's "if any
of these internal indicators" needs. An occurrence takes one kind at most: stage three checks an elementary occurrence only when its
stage-one test holds ("an elementary item that is invalid on format does not undergo a content check"), asking that test again of the
same content, which no stage changes (GR5; GR9 forbids stage two to write the operand). Stage four asks whether the occurrence is
still valid without asking stage three's check again, which may activate a function (§2023:8.4.3.2.4 GR1): an element outside every loop
reads its own indicator (`ind == Valid`); for an element of a table with a content check and an INVALID clause, stage three appends each
occurrence's answer to a per-statement `List<bool>` in walk order and stage four reads it back by a cursor in the same order (both stages
walk the same loops over the same counts). Stage three runs whenever stage four reads its answer, EC-VALIDATE-CONTENT enabled or not, so it
runs in full before stage four (GR4); the held counts of GR7 c keep the walks equal. The indicator is not part of the record (there is no byte substrate, CLAUDE.md "The project").

## 4. The five stages (§2002:14.8.46.3 GR6)

1. **Format (S1 built for numeric, alphabetic and boolean items; S4 built for edited items and for alphanumeric items with `A` or `9` positions).** Per elementary item: PICTURE/USAGE/SIGN compatibility. This is the
   numeric, alphabetic and boolean class tests the compiler already owns, bound as a `BoundClassCondition` and rendered by the one
   condition renderer (§2023:8.8.4.4.4 GR3 n, b, e), reused, not re-derived: a native numeric field folds to true, an image-stored (group
   moved, READ, REDEFINES) one is tested on its characters. A failing item is InvalidFormat and its content is not changed (GR5). An
   EDITED item (numeric-edited, alphanumeric-edited, national-edited) is tested by `BoundPictureConformance`, the content being one its
   PICTURE admits (§2023:13.18.40.4 GR15: each position "will be checked to contain" what its symbol places there). For a numeric-edited
   picture that is the content being a possible result of editing, the round trip the de-editing MOVE makes under EC-DATA-INCOMPATIBLE
   checking (§2023:14.6.13.2 GR4), so one predicate answers both (`CobolEdit.ConformsToPicture`, `FloatEdit.FloatConformsToPicture`; the format-2
   twin `CobolLocaleEdit.ConformsToPicture` reads the locale current at the check, GR19); a suppression, floating or sign position is
   right only where editing puts it, which no position-by-position test sees. An alphanumeric-edited or national-edited picture has only
   simple insertion (§2023:13.18.40.5 GR2, Table 7), so its test is positional (`CobolEdit.SimpleInsertionConforms`: insertion characters,
   'A' by the ALPHABETIC class test under the program's classification, '9' a digit). The same positional test answers an ALPHANUMERIC item whose
   picture holds an 'A' or a '9' beside its other symbols (`PIC A9XX`, `PIC X9`, `PIC 99A`): §2023:13.18.40.4 GR15 goes by symbol, not by category, and GR14
   NOTE 1 says of it that "The symbol 'A' is equivalent to the symbol 'X' except within the execution of a VALIDATE statement"
   (`ValidateChecks.PositionsOf` is the one place that tells which pictures are asked position by position). None raises: the check classifies. The DEFAULT
   value is established for every item §2002:13.16.16 covers, even with no DEFAULT clause. EC-DATA-INCOMPATIBLE raised by
   the format test is non-fatal inside VALIDATE (GR6).
2. **Input distribution.** DESTINATION receivers get the item by an implicit MOVE: the existing MOVE path.
3. **Content (S3 built).** CLASS clause and the level-88 VALID/INVALID entries (§2002:13.16.61 format 5). Subordinate before group
   (GR6c): the content stage walks a `ValidateGroup` with `GroupOrder.AfterSubordinates`.
   Each element carries one `ContentValid` condition (`ValidateElement`), the AND of: every CLASS test that applies to it (its own
   entry's; for an elementary item each group's above it within the operand, §2002:13.16.11.3 GR4), each a class condition bound by the
   class condition's own rules (`ValidationClauseScreen.ClassTest`, retargeted to the element by `ClassTestOn`); and the value sets of the
   content-validation entries that follow its entry, each a `BoundCondition88` over the element. An entry whose WHEN condition is false is
   omitted (GR22): VALID entries give `OR(when_i AND in_i)`, true too when no VALID entry applies (`NOT OR(when_i)`; an entry with no WHEN
   always applies, GR23), INVALID entries `NOT OR(when_i AND in_i)` (GR24). Where §2002:13.16.16.3 GR1 makes stage three read the default
   value and it can differ from the content (a DEFAULT clause's value, a national group's INITIALIZE default), the check reads the
   default temporary under the GR1 condition and the item otherwise.
4. **Relation (S4 built for the INVALID clause).** INVALID WHEN conditions, subordinate before group (GR6d: the same
   `GroupOrder.AfterSubordinates` walk), through the ONE condition renderer. The data phase keeps every INVALID clause an entry writes
   (`ValidationClauses.Invalid`); `ValidateBinder.TryRelationOf` binds them per statement in the declaring element's scope, joined by OR
   (GR6d), into `ValidateElement.RelationInvalid`, with the functions they activate run once per check ahead of the test. The clause takes
   effect only while the indicator is still valid (§2023:13.18.31.4 GR2), so stage four reads the occurrence's indicator, or stage three's
   recorded answer (section 3), asks only the format test of a table element with no content check again, and sets bit 4 (`InvalidOnRelation`). `INVALID WHEN` after the VALUE clause of an entry that is not
   level 88 is this clause, never the VALUE clause's format-5 phrase (§2023:13.18.63.3 SR33; the parser's `contentValidationPhraseHere`).
   A reference either condition makes to an element of the operand reads the default value (section 4a). An element whose content check's
   WHEN phrase activates a function is built: the function runs once per check, in stage three. A container's GLOBAL entry validated in a
   contained program is checked by the condition the container's screen bound in its own scope (`ValidationClauseScreen.ScreenCondition`,
   `ValidationClauseBindings.TryCondition`; section 6, S2's contained-program paragraph), with the counters and defaults the contained
   program's statement establishes. A condition that activates a function or a method is recorded with its activations (a
   `BoundPerEvaluation`), which the contained program's statement runs at each evaluation (§2023:8.4.3.2.4 GR1), through the temporaries the
   screen made, bridged into the contained program (`ValidationClauseBindings.ScreenTemps`, `InheritStep.BridgeScreenTemps`;
   `conformance:cases/13.18.31-INVALID/pb7235-invalid-contained-function`).
4a. **The default value a reference reads (S4 built).** §2023:13.18.17.4 GR1: where stage one establishes a default value, "any subsequent
   reference to that data item during the execution of the current VALIDATE statement uses the default value rather than the actual content of
   the item". The WHEN phrase of a content-validation entry (stage three) and the INVALID clause (stage four) run after stage one, so
   `ValidateBinder.BindWhen` hands each bound condition to `ValidateDefaultReads.Substitute`, which asks `ValidateBinder.ReadOf` of every
   reference. A reference to an element of the operand whose default can differ from its content (a DEFAULT clause's value; the INITIALIZE value
   of an item with a format test, which GR1 a) establishes when the item is invalid on format; a national group's INITIALIZE value) reads the
   default where GR1's circumstance holds for the occurrence it names (`DefaultApplies` over the reference's own place), and the content
   otherwise. Any other reference reads the content: the INITIALIZE value of an alphanumeric or national item, or of a group of alphanumeric
   display items, that contains all spaces is all spaces, and an item that is not an element of the operand has no default. Each such
   reference reads its own temporary of the item's description (`ValidateBinder.SelectionOf`), and each simple condition `c` making references
   `r1 … rn` becomes the evaluation `select(r1) … select(rn); c[ri := read(ri)]` (a `BoundPerEvaluation`, its steps stamped as operand
   evaluations), where `select(r)` is `IF established(r) MOVE default TO read(r) ELSE MOVE r TO read(r)`: both moves copy exactly, since the
   content is moved only where it is valid on format. The circumstances are evaluated when the simple condition is, so an AND or OR that does
   not reach it evaluates none, and the condition grows by one selection per reference, never by a copy of `c` per combination of circumstances (2^n copies).
   The references substituted are those a relation's, a class or sign condition's operand, an arithmetic or boolean term, an intrinsic
   function's argument or a condition-name's conditional variable makes, and a reference modification of the item (the same modification of
   the temporary, `RefModBinder.RefModView`): `conformance:cases/13.18.17-DEFAULT/pb5577-validate-condition-reads-many-defaults` reads twenty
   in one relation and one function argument list. The default values are the statement's (`BoundValidate.Defaults`, one `ValidateDefault` per
   element, shared with stages two and three): each temporary is filled once, ahead of stage one; the value depends on no occurrence and nothing
   of the statement runs before stage one. One whose DEFAULT identifier reads an earlier element's default held per occurrence is filled at its own
   element's place in stage one instead (`ValidateEstablish`; `conformance:cases/13.18.17-DEFAULT/pb8127_default_established_in_order`). A reference in a subscript or a reference modifier's position (a `PositionItemRead`) reads
   its selection there, before the reference it lies in is classified, and the argument of a function activated ahead of the test reads its
   selection filled immediately ahead of the activation, after the step that computes its subscript: the
   substitution is a policy over the generated `BoundOperandRewrite`, so every place the reference walk counts as a reference is
   substituted (`conformance:cases/13.18.17-DEFAULT/pb7235-default-read-in-position`,
   `conformance:cases/13.18.17-DEFAULT/pb7235-default-read-in-function-argument`). A reference through another view of the item (a national
   or bit group's character string) reads the same view of its selection. A table(ALL) function argument (`TableAllPlace`, §2023:15.3 AR14)
   reads each element it enumerates: its selection is the held form of the enumeration (`SendingValueTemp.HoldTableAll`, the
   `BoundHoldTableAll` a function argument's hold makes), each element stored by `select(r)` for that element, and a reference-modified
   argument holds whole elements and modifies each held one (`ValidateBinder.AllRead`;
   `conformance:cases/13.18.17-DEFAULT/pb7235-default-read-in-table-all`). When identifier-1 is a table element,
   a reference to an occurrence outside the operand reads the content: `ReadOf` decides from the two extents where both occurrences are
   literal (`StorageExtent.OfStore`), and otherwise selects the default only while the model's run-time test holds
   (`StorageExtent.WithinAtRunTime`: each table step's occurrence position equal, level by level, and a window's byte offset inside the
   operand's window), each position read as a value by `BoundPositionRead`.
   The operands of the other clauses are read through the same rewrite: a VARYING clause's FROM and BY (`SubstituteValue`), the DEFAULT
   identifier with what identifies it, and the subscripts, reference modifiers and function arguments that identify a DESTINATION or a
   VALIDATE-STATUS identifier (`SubstituteIdentified`). A receiver is stored and never read, and a VALIDATE-STATUS clause moves "the current
   content" of identifier-1 (§2023:13.18.62.4 GR4), so those two items read no default themselves. In a DEFAULT identifier an element that does not
   precede the subject has no default yet, and the reference reads its content
   (`conformance:cases/13.18.17-DEFAULT/pb8127_default_read_in_clause_operands`, `pb8127_default_read_in_clause_functions`).
5. **Error indication.** Set EC-VALIDATE and, per kind, EC-VALIDATE-FORMAT, -CONTENT, -RELATION; then update every
   VALIDATE-STATUS item whose FOR names an element, in data-division order (GR6e, §2002:13.16.60).

EC raising goes through the existing `ConditionRaiseEmitter`/`EcBinder` machinery (`StatementRaiseDeclarations.cs`): the VALIDATE node
is the statement `NodeKindRaises` declares the EC-VALIDATE names for (S1: `EC-VALIDATE-FORMAT`; S3: `EC-VALIDATE-CONTENT`; each later stage adds its name), the emitter
raises with `EmitConditionRaise` when `EnabledHere`, and `ExceptionCatalog`'s existing rows
(`EC-VALIDATE-FORMAT/CONTENT/RELATION` nonfatal, `-VARYING` fatal, `-IMP`) stay. The level-2 name EC-VALIDATE is the category of the
level-3 names, so a directive or declarative naming it covers whichever are raised.

## 5. Syntax and the statement's rules

The parse side is `Grammar/Core/CobolValidation.g4` (`validationClause`, `validateValidPhrase`, `validateStatusClause`), imported by the
parser with the per-edition predicates kept; its printed keywords are those of the cited formats.
Each clause is captured with its entry in `DataBinder` in the source element's clause syntax (`ClauseSyntax.ValidationOf(item)`, a `ValidationClauses`: one ordered list, `Written`, of every
clause of the group, of which the named clauses are readings, and the content-validation entries that follow the entry; the format-5
entry's placement by `CheckValuePlacementPass`, §2023:13.18.63.3 SR25). The statement's syntax rules SR1 to SR5 (§2002:14.8.46.2) are
screened by `ValidateBinder`; SR3 (a VALIDATE-STATUS clause in identifier-1 that references identifier-1 or an item within it) is COBOL4779.

**Clauses a TYPE or SAME AS clause copies.** §2023:13.18.57.4 GR1 and §2023:13.18.49.4 GR1 (§2014:13.18.57.3 GR1, §2014:13.18.49.3 GR1;
§2002:13.16.55.3 GR1, §2002:13.16.47.3 GR1) exclude none of the validation clauses, so each travels "as though the data description
identified by type-name-1 had been coded in place". `Validation` is a field of the item, carried by the one description copy
(`DescriptionCopier`, `ValidationClauses.Compose`), the list whole: a clause added to the group is copied without being named.
The type's clauses stand where the TYPE clause stands, which orders the VALIDATE-STATUS clauses (§2023:13.18.62.4 GR5); INVALID clauses of
both apply; a clause the general format has once that both the subject and the type write is COBOL2423, since the subject's own wins for
VALUE and BASED alone (§2023:13.18.57.4 GR3, GR4). The content-validation entries are copied with the condition-names
(`TypeExpansion.CloneConditions`). `ClauseFacts.SettleValidationClauses` then lists, in data-division order, the entries that have storage
(`ValidationClauseEntries`) and, apart, those of the type declarations (`ValidationClauseDeclarations`), which no VALIDATE statement reaches
(§2023:13.18.58.4 GR2).
A name in a copied clause is bound in the copy: `DataBinder.EnterEntryClauseOf` makes the groups above the clause's subject implicit
qualifiers (§2023:8.4.2.2.1 SR5), so `INVALID WHEN KD = "A"` of a type names the KD of the same copy, however many entries the type
describes, and the same holds of an entry written directly. The rule is about data-names; a condition-name two copies share stays
ambiguous. The screen asks a type declaration what its own text decides (`ValidationClauseScope.Decides`: a clause whose names are all members of
the declaration) and each copy the rest: SR4 of VALIDATE-STATUS, a name outside the type, the level of a PRESENT WHEN subject. A copy whose
source was refused is refused without a second message.

**VALIDATE-STATUS (stage five).** `ValidationClauseScreen.ScreenStatus` asks each clause's syntax rules once per entry (SR1 by the MOVE statement's own
screen, SR2, SR3, the ON phrase's duplicate stage; `ScreenStatusTarget` SR5 to SR8 and, of a level 66 entry, SR4: VALIDATE may not reference one,
§2023:14.9.50.3 SR4, and it is subordinate to nothing, §2023:8.5.1.3.2), and `ScreenStatusOperands` asks SR4 (some VALIDATE statement
of the compilation group reaches identifier-2) once the procedure divisions are bound. Each statement binds, per entry of the operand with
the clause, one `ValidateStatusMark` per identifier-2 that is an element of the operand (`BoundValidate.Statuses`); the emitter runs them after
the exception conditions are raised (GR6e: the indicators are complete when stage five starts). An indicator is NotProcessed (-1), NotAnElement
(-2), 0 (valid) or the OR of the stage kinds that found it invalid: ERROR without ON takes effect on `ind > 0`, ERROR ON a mask on
`ind > 0 && (ind & mask) != 0`, NO ERROR without ON on `ind == 0`, and NO ERROR ON a mask on `ind >= 0 && (ind & mask) == 0`. Several
identifier-2 in one FOR phrase are ORed (GR2 and GR3 say "identifier-2" of the clause, and a clause takes effect when any of them does). The
first clause that takes effect moves its literal-1 or identifier-1 (GR4, GR5); when none does, the subject is initialized (GR6). An entry with
OCCURS takes one status per occurrence (GR8).

## 6. Stages of the build (each a landing: parser + binder + emitter + golden + manifest entry)

- **S1 (BUILT)** the statement, the element walk (groups, REDEFINES views, fixed and ODO tables), the indicator, the FORMAT
  stage for numeric, alphabetic and boolean items, EC-VALIDATE-FORMAT; `BoundValidate`, `ValidateBinder`, `ValidateEmitter`; COBOL1580 and
  COBOL1710 retired, the EC-VALIDATE names resolve. NOT in S1 (DEFAULT is a clause, so it comes with its clause): the DEFAULT value
  of §2023:13.18.17 (S2) and the edited-picture format check (S4).
- **S2 (BUILT)** DEFAULT and DESTINATION (stage 2) and the overlap rules (§2002:14.8.46.3 GR9, GR10). The data phase
  captures the clauses with their entry (`ClauseSyntax.ValidationOf`); `ValidationClauseScreen.ScreenClauses` asks their syntax rules once
  per entry at the start of the procedure phase, in the scope of the source element that declares the entry (a method's own items for a
  method's entry, the object's for the object's, even inside a method's VALIDATE; `DataBinder.EnterEntryClauseOf`), and each
  statement's stage two resolves the operands in the same scope (DEFAULT SR1 and DESTINATION SR3 are COBOL9097, SR3 asking every
  data-name of identifier-1, its subscripts' and reference modifier's included; DEFAULT SR2 and DESTINATION SR1 are the
  MOVE statement's own screen, `MoveBinder.ScreenImplicitMove`); a second DEFAULT or DESTINATION in one entry is COBOL2423 (the
  validation-clauses sub-figure is counted, `ClauseCardinalities` MetaTerms). Each element with a DESTINATION clause reads a default
  temporary of its description (`BoundValidate.Defaults`, filled ahead of stage one: the literal or identifier by MOVE, else the implicit
  INITIALIZE value; stage two moves none for DEFAULT NONE), the per-occurrence condition of §2002:13.16.16.3 GR1 (GR4's own for NONE), and one MOVE per receiver from
  the item and from the temporary. GR9 and GR10 are COBOL9098 through `StorageExtent.CertainlyOverlap`: the operand as subscripted against
  the clause's operand as subscripted, refused only where the overlap is certain at compile time (two literal occurrences of one table are
  disjoint; a run-time subscript overlaps only when the other reference is a whole non-table item containing it). Each statement resolves an
  entry's operands once (`ValidateBinder.OperandsOf`) through the procedure operand chokepoints: identifier-1 of DEFAULT or VALIDATE-STATUS is
  classified as every sending operand (`OperandBinder.FieldOperand`), so a VARYING counter of the entry or an entry above it is a sending
  operand (§2023:13.18.64.4 GR4 NOTE, a default that is then established at each occurrence); a DESTINATION receiver is identified at its
  store (`ValidateBinder.ReceiversOf`, by the rule of `ResolveReceivingAtStore`, the MOVE statement's §2023:14.9.25.4 GR1), so a subscript computed into a temporary reads the occurrence's
  counter and every store stage two made before it; the DEFAULT identifier's identification runs with the steps that fill its default
  (`ClauseOperands.DefaultIdentification`, `ValidateDefault.Reads`), and a VALIDATE-STATUS identifier's ahead of its move
  (`ValidateStatusClause.Reads`). A contained program
  validating its container's GLOBAL record takes the container's clauses AS THE CONTAINER BOUND THEM (`ValidationClauseBindings`): the declaring element's `ValidationClauseScreen.ScreenClauses` binds each GLOBAL entry's operands once, in its own scope, and
  every contained program moves through those operands, never resolving the clause's words in its own scope, so a local item of the
  container (DEFAULT has no global-name rule, §2002:13.16.16.2) and a name the contained program re-declares (§2023:8.4.6.2.1 GR3a reads a
  reference in the element that writes it) are the container's items; their roots are bridged and placed in the contained program
  (`DataForests.GlobalOperandRoots`). The container's PRESENT WHEN, INVALID and content-validation WHEN conditions are carried the same way:
  its screen binds each GLOBAL entry's condition once (`ValidationClauseScreen.ScreenCondition`) and records it
  (`ValidationClauseBindings.RecordCondition`), the items its words name, a condition-name's conditional variable included, are bridged
  with the operands' roots (`DataForests.ValidationOperandItems`), and the contained program's statement evaluates the recorded condition
  through `ValidateBinder.BindWhen`, which substitutes its default reads (section 4a). A GLOBAL entry's operands are resolved by the screen
  as a statement of the container resolves them (`ValidationClauseScreen.ResolveOperands`): a DESTINATION receiver identified at its store, the
  identification of each operand kept with it, and what else the resolution staged (`ClauseOperands.Staged`)
  carried for the contained program's statement, as are the VARYING expressions the screen bound. A function such an operand activates runs
  in the contained program's statement, through the screen's temporaries, which every contained program bridges and places
  (`ValidationClauseBindings.ScreenTemps`: they exist only after the container's procedure phase, so `InheritStep.BridgeScreenTemps` adds
  them before the contained program's procedure division binds, and `DataForests.GlobalPlaceableItems` lists them):
  `conformance:cases/13.18.18-DESTINATION/pb5577-destination-contained-function`,
  `conformance:cases/14.9.50-VALIDATE/pb7235-validate-contained-activations`. The identifier-1 of a VALIDATE-STATUS clause, which stage five
  moves, is bridged with the other operands (`DataForests.ValidationOperandItems`). A variable-length group (a dynamic-length item below it,
  §2023:8.5.1.12) has a default value as any group does: its all-spaces test (§2023:13.18.17.4 GR1 b, c) is the §2023:8.8.4.2.17 comparison
  with the empty carrier of its shape (`ConditionRenderer.VariableLengthGroupRelational`), and its default temporary, DEFAULT identifier and
  DESTINATION moves are the GR9 group moves (`conformance:cases/13.18.17-DEFAULT/pb7235-default-variable-length-group`). A group above an
  OCCURS DEPENDING table is no variable-length group: its DESTINATION moves it at the length its held count gives.
  A DEFAULT identifier that is an earlier element of the operand (GR10's exception) is read as a condition reads it (`ValidateBinder.ReadOf`):
  that element's own default where stage one establishes it, its content otherwise (§2023:13.18.17.4 GR1, GR2). The element's default is held
  first, and the selection steps run ahead of the move into the temporary (`ValidateDefault.Reads`). A later reference to a defaulted item by stages three and four is built in S3 (the content check) and S4
  (the conditions, section 4a).
- **S3 (BUILT)** CLASS and the level-88 VALID/INVALID entries (stage 3), EC-VALIDATE-CONTENT. The data phase captures the CLASS clause with
  its entry and each format-5 entry, named or nameless, as a `ContentValidationEntry` of its conditional variable
  (`ClauseFacts.RecordContentEntry`; `ConditionNameEntryBinder.BindCondition` binds its value set as it binds a format-3 entry, and a named one is also
  an ordinary condition-name, §2023:13.16.4 GR4). `ValidationClauseScreen.ScreenEntry` asks CLASS SR1 and format-5 SR27 (VALID with INVALID) once
  per entry, COBOL9446, and binds each CLASS operand once as a class condition; a FALSE phrase on a format-5 entry is COBOL9446 and the
  format's connective pairing (SR29) COBOL2177. From COBOL-2023 no such entry stands below a group that has one (§2023:13.18.63.3 SR36,
  SR13): `CheckGroupValueDeclarationsPass` asks it with the rule of the group-level initial value, COBOL1702. A container's entry with a WHEN phrase validated in a contained program is checked by the
  condition the container bound (section 4), the functions it activates included. `ValidateChecks.GroupClassCheck` decides how a group's CLASS test applies to each subordinate: an item of the test's own
  classes as it is; an item of another class whose usage is display or national (numeric, numeric-edited, boolean) on its characters,
  a reference-modified view of its whole storage (§2023:13.18.11.4 GR3: "each character of the value"; `ClassView.Characters`); an item
  of another usage, which holds no characters, only for NUMERIC over a numeric item, as the class condition over the item, and
  otherwise not at all (`docs/conformance/3/D-VALIDATE-CLASS-NON-CHARACTER.md`). The VARYING validation leg moved to
  S4: its counters are read only by the WHEN and INVALID WHEN conditions.
- **S4 (IN PART: INVALID WHEN BUILT, stage four and EC-VALIDATE-RELATION; the default value the WHEN and INVALID WHEN conditions read,
  §2023:13.18.17.4 GR1, BUILT, section 4a; PRESENT WHEN format 2 and with it the selection among REDEFINES views, §2002:13.16.42.3 GR3,
  BUILT, section 2; the stages run whenever a condition activates a function, checking on or off, BUILT; the VARYING validation leg and
  EC-VALIDATE-VARYING, BUILT, section 2; the edited-picture format check, BUILT, section 4; the held occurrence count, GR7 c, BUILT, section 2;
  the RECORD VARYING fill, GR8, BUILT, section 2)**.
- **S5 (BUILT)** VALIDATE-STATUS (stage five, section 5), COBOL1708 and `DeclinedFacilityPass` deleted, the grammar fragment renamed
  `CobolValidation.g4`, `docs/conformance/` module A.4.14 claimed, rows closed by `record_verdicts`. The remaining COBOL7363 sites are
  guards no known program reaches (kb/Work PB7235 landed; Annex A.4.14 claimed).

## 7. Tests

One positive golden per clause at its introducing edition (2002) and one refusal below it (COBOL0900, existing matrix row
`validation-clauses-2002`); runtime goldens compute expected values from §2002:E.19.7.1 (the spec's own worked examples:
USAGE DISPLAY and non-display items), not from observed output. Sort and file I/O tests (I11) are not reached: the
statement reads storage only; a FILE SECTION operand is covered by the GR8 fill golden (`pb5577-validate-record-varying-fill`).
