# Wise Owl COBOL — Edition Validation (reserved words + edition diagnostics)

> **Status: LIVE. The ONE `VersionConformancePass`
> (`src/WiseOwl.Cobol.Compiler/Validation/VersionConformancePass.cs`) is the SOLE edition gate — a TWO-ARM pass
> (parse-tree arm + bound-tree arm) over the bound run unit that runs after bind and before emit, so the binder
> is edition-AGNOSTIC (save the documented exception ledger, DESIGN-version-conformance-pipeline §1.1). It owns the §2023:8.9 reserved-word funnel and routes every version-gated construct through the
> ONE `ConstructRegistry.Check`; the reserved-word tables and the construct registry are its inputs. The test of it is
> `docs/VERSION_TEST_MATRIX_DESIGN.md`; the canonical edition-gating mechanism doc is
> `docs/rearchitecture/DESIGN-version-conformance-pipeline.md`.** This is the canonical deep-dive for the
> validation subsystem — the pass in `src/WiseOwl.Cobol.Compiler/Validation/` plus the edition tables/registry in
> `src/WiseOwl.Cobol.Editions/`.

## 1. What it is

The syntax-side half of the four-compilers-in-one obligation (`--std 85|2002|2014|2023`, default 2023): every
construct carries (1) its full ISO behavior in every edition that HAS it and (2) the correct DIAGNOSTIC in
every edition that LACKS it — not-yet-introduced (COBOL0900), reserved spelling (0901), removed (0902),
obsolete/archaic (0903). Severity is two-axis: **strict** (default; removals reject) vs **`--permissive`**
(the documented migration mode, owner decision 4: removals compile with warnings and the pre-removal
semantics). A removal without effect on the program compiles with a warning by default, and `--strict` refuses it
(DESIGN-edition-framework §2.12).

## 2. Architecture

- **Channels** (`Binding/EditionContext.cs`): `Diagnostics` is ERRORS-ONLY (any entry fails the
  compile); `Warnings` never fails; **`Removed(code,msg)` is THE severity seam** — error strict / warning
  permissive; one policy, every emit site. Carriers: `CompilerDriver.Options.Edition` (its `EditionInfo.Permissive`),
  the warnings of `Result.Diagnostics` (every outcome), CLI `--permissive`, warnings always printed to stderr.
- **The pass** (`Validation/VersionConformancePass.cs`): THE single post-bind edition-conformance pass — a
  TWO-ARM pass over the bound run unit, run as the manifest's NAMED TERMINAL pass (`CompilationGroupBinder.GroupTail`;
  Requires `StorageComputed`, Produces `EditionConformanceChecked`) INSIDE `CompilationGroupBinder.Bind`, so the Bind
  result already carries every edition diagnostic and the driver HALTs before emit if errors are present (no
  codegen on an errored tree). The **parse-tree arm** (`ConformanceWalk`, a visitor over the generated
  `CobolParserCoreBaseVisitor<object?>` — no listener is generated) fires every SYNTACTIC introduction/removal/
  phrase gate, each in the `ConstructGate` of the grammar fragment that defines its rule (`Validation/EditionGates/`), + the `CobolWordGate` §2023:8.9 reserved-word funnel on the construct's RECOGNITION; the **bound-tree
  arm** fires only the genuinely-SEMANTIC gates whose identity is a RESOLVED bound fact (MOVE figurative-category,
  plus the gates conditioned on file-organization / access-mode / USAGE / pointer-category). Recognition-based
  syntactic gating is required so an introduction gate names its edition even when the below-edition construct
  ALSO fails to bind: the bound node it would have produced is dropped (`BoundUnsupported`/`BoundNop`), but its
  PARSE node is always present. Every parse-arm gate goes through `ConformanceWalk.Check`, which reports a construct once among the FORMAT PHRASES of one
  statement or entry (`ConformanceWalk.PhraseOwnerOf`: a `...Phrase` or `...Clause` node that is one of the nearest `...Statement` or
  `...Entry` node's own phrases): a phrase the format allows once, written twice (GOBACK's `(raisingPhrase |
  statusPhrase)*`, a data description entry's clauses in any order), is one construct whose repetition is the binder's own error
  (`ChoiceIndicators.AtMostOnce`). Every other occurrence (a subscript, a function call, a literal at another site) is independent
  and refused where it stands. The binder is edition-AGNOSTIC (save the documented exception ledger, DESIGN-version-conformance-pipeline §1.1: a gate on a fact that the bind resolves and the bound tree does not carry on, such as
  a user-function call against an intrinsic FUNCTION, which are syntactically identical). ALL severity routes through `Removed()`/the registry
  (see `docs/rearchitecture/DESIGN-version-conformance-pipeline.md`).
- **Positions** (`WiseOwl.Cobol.Editions/DiagnosticCursor.cs`, `Binding/DiagnosticCursorAt.cs`,
  `Frontend/Common/SourceLineMap.cs`): every diagnostic names the file, line and column the USER edits, in the
  `file(line,col): ` shape the parse layer prints, through TWO structural mechanisms — no report site passes a
  location. (1) **The diagnostic CURSOR**: `IDiagnosticSink.Cursor` (a default no-op member) is positioned by the
  walkers with `using var _ = sink.At(ctx)` — `StatementBinder.BindStatement` per statement (nested statements
  restore), `DataEntryBinder.BindEntries` per entry (+ the FD/SD/SELECT/I-O-CONTROL/SPECIAL-NAMES/OBJECT-COMPUTER/RD/
  USING loops), `ProcedureTableBuilder` per declarative section / procedure unit, the post-build model passes at
  `DataItem.DeclaredAt` (captured from the cursor when the item is bound; a TYPE / SAME AS copy carries its template
  member's, so a fault of PLACEMENT born at the reference — the file-section ban on a dynamic-capacity table, the OCCURS
  DEPENDING ON placement rules, the seven-subscript limit — is positioned at `DataItem.ReferenceSite`, the entry that wrote
  the clause; a fault whose every involved entry lies inside the one copy is the declaration's fact and
  is reported there only, `DataItem.IsCopiedUnder`), and the two parse-tree passes through
  `Validation/CursorFollowingVisitor` (the cursor follows the walk, restored on exit), and a data REFERENCE is positioned
  at its own first token by `ReferenceResolver.ResolveImpl`, the one chokepoint every verb's operand resolution passes
  through, so an undefined or ambiguous name (COBOL1639) on the continuation line of a long DISPLAY / MOVE / ADD names that
  line and column and not the statement's first token (`DISPLAY`'s operand screens position per operand,
  `AcceptDisplayBinder.BindDisplay`). What the binder reports about an operand AFTER the
  resolution is positioned by the member that reports it, because the resolver's scope has closed: the expression mapping
  (`ArithmeticExpressionBinder.RefExpr`, `FieldOperand`), the receiving chokepoint (`ResolveReceiving`, `RefuseNonReceivable`), the
  arithmetic resultant's category screen (`ScreenResultant`) and the literal screens each open `At(...)` on the operand,
  so COBOL1637, COBOL0844, COBOL1675 and the receiving bars of a continued statement name the operand's line and column.
  A pass that runs AFTER the
  bind, over the BOUND tree (`VersionConformancePass`'s bound-tree arm: the SORT/MERGE/COMMIT/ROLLBACK placement
  rules, the SET and MOVE statement gates), has no parse tree to read, and a bound node carries no span: the
  position is `BoundStatement.At`, stamped on every statement node by the same funnel (`StatementBinder.BindStatement`), read by `WalkStatement`; its data gates position at `DataItem.DeclaredAt` and its `>>COBOL-WORDS`
  SR3/SR4 checks at `CobolWordsOp.At`. A NEW bound statement node or a new gate over one inherits the position.
  `EditionContext` implements
  the cursor for real and `Error`/`Warning` stamp the prefix AUTOMATICALLY; no cursor ⇒ the bare
  `error CODE: message` (a diagnostic about the unit as a whole — never a fabricated line). (2) **The ORIGIN LINE
  MAP**: the cursor is in RESULTANT-text space (the ANTLR token line and column after the reference-format
  conversion, COPY / REPLACE / continuation joins); `EditionContext.LocationOf` maps it to the source file, physical
  line AND physical column (the fixed-form program text keeps the columns it was written in) through
  `FrontendResult.LineMap`, the table the
  preprocessing chain builds (`MappedText`/`OriginWriter` through the normalizer, the CC+COPY driver, REPLACE) —
  the same map the parser listener, the directive stages' diagnostics, `EXCEPTION-LOCATION`'s line identifier and
  the bound tree's DEBUG-LINE `SourceLine` fields (`BinderContext.SourceLine`) consume. The `>>TURN` / `>>FLAG` /
  `>>REF-MOD-ZERO-LENGTH` anchors stay in resultant space by design (event lines compared with token lines).
  **A rule asked of a bound operand stands at the operand** (`src/WiseOwl.Cobol.Compiler/Binding/WrittenPositions.cs`): the binder of an operand gives the node it returns
  the place it is written at (`WrittenAt`, which takes no part in the record's equality), and a method that judges the operand opens
  `using var _ = edition.On(operand);`. An item reached from a written group stands at the group (`PlaceCursor`), a rule about a clause of a file
  control entry at the clause (`FileModel.WrittenClauses`), and one about a word of a COPY statement at the word. `OpeningNamePositionTests` holds it.
  A new walker positions the cursor once at its loop; a new line-count-changing preprocessing stage is written
  MAPPED (its string overload = the mapped one's `.Text`). Tests: `DiagnosticPositionTests`,
  `SourceLineMapTests`, `conformance:cases/15.30.3-Returned-value-rules/pb82_exception_location_source_line`.
- **The band** (`WiseOwl.Cobol.Editions/EditionCodes.g.cs`): 0900 introduction / 0901 reserved word / 0902 removed /
  0903 obsolete-archaic. Pinned pre-band codes kept: 0801/0802 (digit capacity), 0873 (DATA RECORDS),
  0810/0811 (ALTER / bare GO TO), 0882 (CALL ON OVERFLOW) — their sites route through `Removed()` unrenumbered.
- **Reserved words**: `scripts/gen-reserved-words.ps1` derives the
  per-edition table from its sources — the in-repo ISO 2023 §2023:8.9 list (authoritative for 2023), VCR row 32
  (the Annex E.2 item-25 additions), the ISO 2002 §2002:8.9 list (authoritative for 2002), the ISO 2014 §2014:8.9 list (authoritative for 2014), the §1985:IV.8 list (authoritative for 85), and GnuCOBOL's 85 and 2002 word lists as cross-checks (curl disk-to-disk into the gitignored `.cache/`;
  GPL files stay out — only derived FACTS with provenance are committed).
  Outputs: `WiseOwl.Cobol.Editions/ReservedWords.Table.cs` + `tests/version-matrix/reserved-words.json`.
  Conservative policy: only `confidence: high` rows reject. Annex E.2 item 25 cross-checks the 2014 and 2023 lists in both directions; a CCVS-85 program that uses a word as a user-defined word would PROVE it unreserved at 85
  (none does; an ORDER override would misread ST127A's WITH DUPLICATES IN ORDER keyword), and the
  2002 Annex F.1 item 6 list of the words 2002 ADDED holds the 85 flag to the text. Consumers go through **`ReservedWordSet`** (the per-unit D9 seam — the
  2023 COBOL-WORDS directive mutates the effective set per compilation group).
  **The funnel** (`CobolWordGate.CheckCobolWord`) checks IDENTIFIER occurrences (the whole newly-reserved payload) and the tokens of
  `CheckedTokenTypes` wherever they stand; every other context keyword (the screen, report and OPTIONS words) is checked
  position-aware, only where the word is provably a user word (`IsProvableUserWordPosition`), because the
  permissive grammar can bind those keywords into optional entry-NAME slots (the RW104A COLUMN case).
  ⛔ **Content-filter rule (tripped 4×):** no word list ever transits a conversation stream in any form —
  scripts print counts only; regeneration is disk-to-disk.
- **The registry** (`WiseOwl.Cobol.Editions/ConstructRegistry.cs`): the in-code rendering of the canonical
  `tests/version-matrix/constructs/`; `ConstructRegistry.Check(edition, sink, id, where)` is THE gating entry
  point (introduction → error both axes; removal → `Removed()`; obsolete → 0903 warning; dual-obligation
  WINDOW rows use 0900 for the introduction edge and their code for the removal edge). The registry is the data source of the
  `VersionConformancePass` and of the ledger's gates (DESIGN-version-conformance-pipeline §1.1).
  `status: "pending"` rows are catalogued and frozen, and the matrix does not compile them.
- **Declined optional elements.** An Annex **A.4** optional element whose support `docs/CONFORMANCE.md` §5 records
  as not supported (parametric polymorphism, COBOL0822) is refused by name through the ONE seam `EditionContext.Declined`,
  never a generic parse error and never accepted inert. It is an **Error**, not the warning of the A.3 accept-inert band (COBOL1778): A.4.1 accepts an
  optional element's syntax "only when support … is claimed", so accepting it IS the non-conformance. No
  exception-name is declined: every module that owns one is claimed (`EcNameResolution.Advise`).
- **The suite** (`conformance-suite/`, `ConformanceSuiteRunner`): each case is compiled at the editions it states, and a must-reject
  case names its line and is held to a diagnostic there.

## 3. The live gates

85→2002 removals (0902): LABEL RECORDS · VALUE OF · DATA RECORDS (FD+SD, pinned 0873) · MULTIPLE FILE [TAPE]
· MEMORY SIZE · SEGMENT-LIMIT · WITH DEBUGGING MODE (modelled clauses gated at
their nodes) · the five identification comment paragraphs · REMARKS (no held edition has it, so every edition refuses it)
· STOP literal (85 semantics implemented: `BoundStopLiteral` → operator channel/stderr + continue) · OPEN
REVERSED · **the notInGrammar 85-acceptance gates (VCR Table 7 rows 7.15–7.18): RERUN (the integer-1 RECORDS form provided, the other forms without effect)
· ENTER (BoundNop; system-name operands outside the funnel) · USE FOR DEBUGGING (the '85 debug module, VCR
Table 7 row 7.17 — the '85 dual posture: comment-treated without WITH DEBUGGING MODE [DB103M], and, WITH the
switch, the ON procedure-name / ALL PROCEDURES leg is MODELED — the DEBUG-ITEM special register + procedure-entry
triggers with the START PROGRAM / SPACES / PERFORM LOOP / FALL THROUGH DEBUG-CONTENTS taxonomy, object-time
switch `RunUnit.DebugMode` default ON; a DEBUG-* register reference under the switch resolves to the register,
never the false 0901; the data-name, ALL REFERENCES OF, file-name and cd-name triggers are modeled (CONTROL_FLOW_DESIGN D20), and so are the section subject, the
ALTER, SORT/MERGE and USE PROCEDURE causes; a DEBUG-ITEM operand is legal and never a trigger, and an operand no arm classifies is the internal-error net COBOL2362) · section-header
segment-numbers (both header rules)**. XOR / EXCLUSIVE-OR are user words below 2023. 2014→2023: CLOSE WITH LOCK · CALL ON OVERFLOW (0882). Windows:
EXIT METHOD/FUNCTION (2002→2023). Archaic 0903 @≥2023: EXIT PROGRAM · NEXT SENTENCE. Reserved-word intervals:
COMMIT@2023, RAISING@2002, RECEIVE + END-RECEIVE (reserved at 85 and 2002 → free 2014 → re-reserved 2023). Pass
`Removed()` sites (pinned pre-band codes): ALTER 0810 · bare GO TO 0811 · CALL ON OVERFLOW 0882.

## 4. The measurable criteria

1. **INV-1 permissive:** `scripts/version-continuity-sweep.sh` reports 0 BREAKS;
   every ≥2002 STRICT failure of an 85-green traces to a recognized edition-band code —
   08xx, 09xx or 15xx (`VersionMatrixTests.EditionBandCode`).
2. **INV-1-STRONG at the default edition:** `WISEOWL_COBOL_NIST_STD=2023 WISEOWL_COBOL_NIST_PERMISSIVE=1` over the
   golden run is byte-exact (a step of CI, `.github/workflows/build-and-test.yml`).
3. **INV-2 both ways:** every construct catalogue row's f(case,V) matrix green (strict cells + the removed-
   permissive theory + the obsolete-warning theory); reject cells carry their `expectDiagnostic`.
4. **Negative witnesses:** every active registry row is compiled at each edition that lacks the construct and must be refused with its code.
5. **§2023:4.2.2:** the selectable conformance-checking suboption is `--conformance-checking on|off`, on by default.

## 5. Performance

The conformance pass is one visitor pass over the already-built parse tree plus a light bound-tree walk:
full-pipeline CLI compiles of a large NIST program (SQ207M) measure ~1.3–1.4 s wall
(parse+validate+bind+emit+Roslyn, Debug) — the pass is noise.
