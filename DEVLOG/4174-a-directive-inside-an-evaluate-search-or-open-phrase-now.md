## Entry 4174 — 2026-11-30 04:42 PST — A directive inside an EVALUATE, SEARCH or OPEN phrase now draws COBOL2344 (PB6387); COBOL7282 names a function a function (PB5557); PB6114, PB6207: a section header after MOVE CORR reports the missing period, and `IF N > 1 AND .` names what it lacks; An implementor setting the runtime cannot read stops the run, inside the activation boundary (PB5918); Listing: the character-position rule and the printed-line decision each written once; the enum converter built in source (PB6227, PB6324, PB6326); PB1754 group D: one activation model for the exception engine, CA1062 decided once, one roster lookup, one INHERITS walk, one method-header builder, one specifier rule, one method-prototype screen; PB1754 group A: the activation's facts ride on its frame, ProgramEmitter in three owners, the values layer's raise contract decided, and two review findings answered

### A directive inside an EVALUATE, SEARCH or OPEN phrase now draws COBOL2344 (PB6387)

DirectivePlacementPass.IsContainer treated every parse rule named `...Clause` as a boundary in every division. Four
procedure-division statement phrases carry such names (evaluateWhenClause, searchWhenClause, searchAllWhenClause,
openClause), so `>>PUSH ALL`, `>>POP ALL`, `>>FLAG-02` and `>>FLAG-14` written before WHEN or between OPEN's file
groups were taken as sitting between clauses and drew nothing, though no statement boundary lies there
(§2023:7.3.22.3 SR3, §2023:7.3.15.3 SR1).

Fix: IsContainer, the one predicate both walks of InnermostContainer use, counts a `...Clause` rule as a container only
when no StatementContext encloses it. Data, environment and identification clauses, and the procedure-division header's
own clauses, are unchanged. Probe: PushPopAllPlacementTests.StatementPhrases_AreInsideTheStatement (5 inline cases:
EVALUATE WHEN, SEARCH after the subject, SEARCH WHEN condition, SEARCH ALL WHEN condition, OPEN group) each draw one
COBOL2344 naming the statement; the same program with the directive between statements draws none. A gap just after a
nested statement (AT END DISPLAY ... then WHEN) stays a boundary, as for IF X = 1 followed by a directive.

Tests: PushPopAllPlacementTests plus the Directive-named unit tests, 705 passed, 0 failed. Build 0 warnings, 0 errors.

### COBOL7282 names a function a function (PB5557)

Re-probe: a FUNCTION-ID describing external record EXR, with a program holding EXR under OTHER-EXT, printed "described in program 'FEXT'". `ExternalRecordNameRules.Check` now writes "function" when the owning unit `IsFunction`, "program" otherwise (a prototype has no data). Sibling sweep: grep for `described in program` in src finds this one site. Tests: `ExternalRecordNameKindWordTests` (2 passed, filtered dotnet test); no code or conformance change, wording only.

### PB6114, PB6207: a section header after MOVE CORR reports the missing period, and `IF N > 1 AND .` names what it lacks

Two wording defects of the parser's error strategy, one root file pair.

**PB6114.** Hint 0c' (PB6096) read the word after a completed MOVE/ADD/SUBTRACT CORRESPONDING as a second receiver. Re-probe at 2023: `MOVE CORR G1 TO G2` then
`S2 SECTION.` gave COBOL2269 at every edition. The hint now also yields to `OffendingPosition.WritesAHeader` (the PB4706/PB4770/PB4845 exclusion), so the missing period
is reported as COBOL0307. The sibling readers of a completed statement (`SearchFormatShapeMessage`, `MnemonicSuffixMessage`) fire only on keyword tokens (WHEN, END-SEARCH, '(', OF, IN), so none can take a header word.
Golden `pb6114-move-corr-then-section-header` (refused at 85, 2002, 2014, 2023).

**PB6207.** Re-probe: `IF N > 1 AND .` gave the bare COBOL0001. After AND/OR the abbreviated combined condition (§2023:8.8.4.12.1) admits an operand and a relational operator;
the symbol test of `AdmittedKinds.Refusal` read the operators as a sign that an operand was complete. The operator tokens (FIRST of `comparisonOperator`) are now removed from the operand set
where the period stands in an operand list and the position also admits a user-defined word, and "a relational operator" joins the alternatives named. After a completed operand (`IF N.`)
no word is admitted, so that case is unchanged. Golden `pb6207-if-and-no-operand` (all four editions, COBOL5506). At 1985 `AND.` with no space is COBOL7672 first, so the golden writes `AND .`.

Targeted tests: ConformanceSuite refusals filter 12583 passed 0 failed; unit ParseRecovery/WrittenKindRefusal/CobolWordsDrift/TokenSpanDrift/EditionReadDrift/DiagnosticRegistryDrift 445 passed; ReservedWordPosition 199 passed;
`generate.py --check` GREEN; `work.py check` clean. Self-review: one mechanism per fix, no new code, a derived token set rather than a hand list.

### An implementor setting the runtime cannot read stops the run, inside the activation boundary (PB5918)

**The defect.** `COBOL_COLLATION_CACHE` and `COBOL_COLLATION_CACHE_EVICTION` dropped a value they could not read and ran under the
default with no message (kb/Work PB5918, the sibling class of PB5839's clock pin). Re-probed on the base build (4d4dfa16a6): a DISPLAY
program run with `COBOL_COLLATION_CACHE=abc`, `=-5` or `COBOL_COLLATION_CACHE_EVICTION=lurr` printed `RAN`, exit 0.

**The sweep.** The same class had three more arms among the runtime's environment readers: `COBOL_COLLATION_WARMUP` warmed up for any
value but four lower-case words (so `OFF` warmed up), `WISEOWL_COBOL_KEYCHECK` left the key check on for any typo (`OF`), and
`WISEOWL_COBOL_SORT_MEMORY` kept 128M for a value that was not a size. `WISEOWL_COBOL_CLOCK` and `WISEOWL_COBOL_DEBUG` already stopped;
the remaining readers take any text (paths, names, locale tags) and have no unreadable value.

**The fix.** `Control/EnvironmentSetting.cs` holds the one stop, `Unreadable` (a `CobolImplementorFatalException` worded
`VAR='value' is not <vocabulary>; unset it to <default>`), and the one on/off vocabulary, `Switch` (ON, 1, TRUE, YES / OFF, 0, FALSE, NO).
Every arm now uses them, the clock pin and the debug switch included. A stop can surface only inside an activation boundary, and
`CollationRuntime.Initialize` ran in the `RunUnit` constructor, which the generated `Main` runs before `RunModule`'s boundary exists,
so it moved into `ProgramTable.RunOnThisThread` and `CallFromHost`. `FileRegistry.KeyCheck` and `SortFileTable.Memory` now read at
first use. The collation layer names no root-namespace type (DESIGN-architecture-review §8.1), so `CacheConfig.FromEnvironment`
throws a `FormatException` and `Initialize` stops the run with its message. After the fix, `COBOL_COLLATION_CACHE=abc` prints
`abnormal run-unit termination: COBOL_COLLATION_CACHE='abc' is not off, false, 0 or a positive number of keys; unset it to keep the
default (8192 keys)`, exit 1. The warm-up, key-check and sort-memory probes stop the same way, and the valid and blank values still run.

**Tests.** The tests read values, never the process environment: an unreadable value set there would stop every run unit a parallel
test class starts. `EnvironmentSettingTests` (new), `CollationKeyCacheTests.Config_Parse_*`,
`FixedFileAttributeFormatTests.AnUnreadableKeyCheckValue_StopsTheRun_NamingTheVariable` and
`SortWorkBoundTests.AMemoryValueThatIsNotASize_StopsTheRun` cover them. No golden: no COBOL program can set an environment variable.

**PB5900** came in the same group and was not worked: the owner's hold on 2014 stands (its sixth planning, PB6183).

### Listing: the character-position rule and the printed-line decision each written once; the enum converter built in source (PB6227, PB6324, PB6326)

Wave 20262190 group A, three R2 findings of the PB1754 review, behavior-neutral.

**PB6227, the character-position rule.** The renderers re-spelled "a valid surrogate pair is one position" four times
(`TextListingRenderer.IndexAfterPositions`, `Positions`, `Wrap`; `HtmlListingRenderer.SourceWriter.Marked`), the compiler's
`SyntaxSpanBuilder.Finish` counted pairs backwards, and `ReferenceFormatMap.CharacterPositionAt` did the same in the front end.
The Listing assembly references no project, so it now carries the listing side's one definition, `ListingPositions` (public, for
a reader of a JSON column too); every listing site and `SyntaxSpanBuilder` call it (the compiler cannot see the front end's
internal `CharacterPositions`), and `ReferenceFormatMap` calls `CharacterPositions.PositionAt`. Two drift tests in
`PhysicalLinesDriftTests`: the two definitions answer alike on all 341 texts of up to four of {X, space, high, low}, and no other
site under the Frontend, the Listing assembly or Compiler/Listing spells a surrogate test. Re-probe: the six sites were read at
the base (ac48bc9080) as the note describes; the backward pair count equals the forward walk (a low surrogate is paired only
after a high one, which always starts a character).

**PB6324, whether a line prints.** `ListingLine.Printing` (`Printed`, `NotListed`, `ReplacedWithDateCompiled`) is derived from
`Listed` and `Replacement` in the model, `[JsonIgnore]`, so the JSON listing is unchanged and a reader derives the same answer.
The text renderer's source rows, `HtmlListingRenderer.HiddenReason` and the statistics count read it. `Unlisted` still counts
`NotListed` only (neutral); its description, and the schema's (regenerated, descriptions only), now say so. Whether it should
also count the DATE-COMPILED entry lines is a defect lead in the report.

**PB6326, the enum converter.** `EnumNameConverterFactory.CreateConverter` no longer calls `Activator.CreateInstance`: it closes
the source-written `ConverterOf<T>` (`new EnumNameConverter<T>(laterMinor)`), so the constructor's call is visible to the compiler,
CA1812 and the census (R0-0188 answered), and deleting the constructor fails the build.

`docs/rearchitecture/DESIGN-listing.md` sections 4.5, 4.6 and the HTML source paragraph describe the new shape.

Self-review: architecture (one definition per assembly side, pinned; the printed answer has one owner), full code (each rewrite
equals the code it replaced, including `CharacterPositionAt` past the text's end and before 0, and `Wrap`'s last piece),
performance (`SyntaxSpanBuilder` now scans each prefix for a surrogate, vectorized; `CaretRow` gains the fast path), duplication
(no surrogate test left in the scanned trees outside the two definitions).

Verdicts: unit `Passed! - Failed: 0, Passed: 1172` (filter Listing, PhysicalLinesDrift, CharacterPositions, ReferenceFormat,
SourceTextClass, ArchitectureEdges); conformance `Passed! - Failed: 0, Passed: 100` (filter Listing); `=== ARCH-ORACLE: IDENTICAL —
23833 cases (baseline ac48bc9080ec, new b7c040cc8ffa) ===`.

### PB1754 group D: one activation model for the exception engine, CA1062 decided once, one roster lookup, one INHERITS walk, one method-header builder, one specifier rule, one method-prototype screen

Wave 20262184 group D lands seven R2 findings of the PB1754 architecture review. Each is a restructuring with no inventory row. The group's other four notes (PB6247, PB6294, PB6291, PB6286) stay open for the next link of the chain.

**PB6305: the exception engine has one activation model.** The test-only parameterless `ExceptionEngine()` is deleted. It forced a nullable `IActivationIdentity` and five `?? 0` fallbacks (StagingFor, IsForThisActivation, ConvertObjectPropagationToNamed, PushPerformFrame, RunTopFrame), so an engine built that way read both activation identities as 0. That model lets a staged RAISING condition be taken by the activation that staged it, which ModuleStack never produces. Every unit test now builds `new ExceptionEngine(new ModuleStack())`, the product's activation record. No test staged and took a condition in one activation, so no expectation changed. The removed shipped member leaves PublicAPI.Shipped.txt and bumps the runtime major from 35 to 36 (`abi_pin.py bump --runtime-major`).

**PB6306: CA1062 is decided off once.** `src/.editorconfig` sets `dotnet_diagnostic.CA1062.severity = none` for every product assembly. The stated reason is Nullable=enable: the compiler checks every caller of a non-nullable parameter. DESIGN-architecture-review §5.5 records the disposition, so no R4 wave adds ThrowIfNull guards. The note's 2026-11-27 addendum (five compiler model members) is the same mechanism and is covered by the same file.

**PB6240: every roster lookup is MethodRoster.Find.** MarkRoster, the property accessor-pair check and InterfaceConformsTo no longer pass FindMethod/FindFactoryMethod as delegates, method groups or a dictionary. The sibling sweep (`grep -rn "FindFactoryMethod\|FindMethod("`) found one more, `OoBinder.OoBindClassInvoke`. `MethodRosterLookupDriftTests` now refuses any use of the two half lookups in code outside MethodRoster.cs and OoClassSymbol.cs.

**PB6249: one INHERITS walk per symbol kind.** `OoClassSymbol.Lineage()` (self first, nearest first, cycle-safe) and `OoInterfaceSymbol.InheritedClosure(includeSelf)` (nearest first, breadth-first in clause order, never self as ancestor) replace about a dozen hand walks that used a stack, a queue and a recursion. `ClassLineage` and `InterfaceLineage` are deleted. The new `InheritanceClosureDriftTests` refuses a `.Base` loop step, an `.Inherits` worklist or recursion step, and a symbol worklist outside the two homes. The order changes only where one interface INHERITS two or more others, and membership is unchanged.

**PB6238: one method-header builder.** `OoClassTable.Build`'s `MethodHeader(m, owner, isFactory)` builds every source method symbol. It derives the §2023:11.7.4 GR1a accessor roster name, the C# name, the property facts and the §2023:11.7.3 SR1 AS-literal screen once. It is used by the prototype arm and by one loop over the OBJECT and FACTORY halves, and the prototype arm keeps its order of diagnostics. The new `MethodHeaderBuilderDriftTests` pins one construction per origin.

**PB6293: one REPOSITORY specifier word-to-symbol rule.** `ObjectClassNames.ClassSpecified` / `InterfaceSpecified` (Binding.NameTables, where the SymbolTable decomposition moved the class names) hold the §2023:12.3.8.4 GR2 rule. Find and ResolveSpecifier ask it. The SR6 / SR9 screens and the SR16 property check ask ResolveSpecifier, so the property check now imports like every other asker. `GroupClassNamed` / `GroupInterfaceNamed` are deleted, and `OoNameResolutionDriftTests` adjudicates the ResolveSpecifier callers.

**PB6239: one screen per misplaced part of a method prototype.** A method prototype is a method definition (§2023:9.3.7), so the METHOD rows of OoEnvironmentRules and OoDefinitionRules refuse its CONFIGURATION, INPUT-OUTPUT, FILE, WORKING-STORAGE, REPORT and SCREEN sections. `PrototypeUnitRules.ScreenBody` used to refuse the same sections again under §2023:10.6.2 SR4, so each drew COBOL2644 or COBOL1519 and also COBOL2272. Asked for a method prototype, it now covers only what no method rule does: SR4 a) ARITHMETIC, e) LOCAL-STORAGE and f) the body. The new `MethodPrototype_MisplacedPart_DrawsOneError` asserts one error for each part.

Rows re-verdicted: none (every note is `process_only`, `closes_rows: []` with its reason). The gate verdict and the self-review are in the wave report.

### PB1754 group A: the activation's facts ride on its frame, ProgramEmitter in three owners, the values layer's raise contract decided, and two review findings answered

Wave 20262216 group A finishes the chain wave 20262184 group D began. It replays that group's eight commits onto main and merges train 20261129T021542Z. It answers that train's two review findings, lands PB6294 and PB6286, and decides PB6247's route. PB5900 stays under its owner hold: 2014 waits until the other editions are complete.

**The replay.** Main's SymbolTable decomposition (PB6481 to PB6485) moved `SymbolTable.ClassNames` into `Binding.NameTables.ObjectClassNames`. So PB6249's `AllPrototypes` walk and PB6293's `ClassSpecified` / `InterfaceSpecified` rule were re-applied there, and the drift test's message names the new owner. One sibling of PB6305 had landed on main since: `UncheckedAbortNamesNoConditionTests` built a parameterless engine, and it now builds over a `ModuleStack`.

**Review finding R1-2 (PB6207).** The summary of `AdmittedKinds.RelationalOperators` cited §2023:8.8.4.5, the simple condition-name condition. It now cites §2023:8.7.5, the relational operators (cite.py OK).

**Review finding R1-4 (PB6387).** The directive placement predicate treated the procedure division header's USING, RETURNING and RAISING phrases as clause boundaries. As a result, `>>PUSH ALL` written between USING and RETURNING drew no COBOL2344. The procedure division header is part of the procedure division and is not a statement, so a directive written inside it is not between two statements (§2023:7.3.22.3 SR3, §2023:7.3.15.3 SR1). Under the procedure division, `IsContainer` no longer counts any `...Clause` rule as a boundary. `InnermostContainer` returns the procedure division itself for a gap before the header's period. The gap after the period, before the first statement, is still allowed. `PushPopAllPlacementTests.ProcedureDivisionHeader_IsNoStatementBoundary` has three cases.

**PB6294: one activation context per frame.** Four facts belong to one activation: the nonfatal selector, the COBOL-85 edition answer, the activator's EC-EXTERNAL mask and the activator's EC-FLOW-APPLY-COMMIT checking. They were settable `ExceptionEngine` properties. `CallProgram` saved and restored all four by hand, `RunMain` two of them, the emitted method prologue the selector, and `DescribeAtMethodActivation` the mask. Now they form one `ActivationContext`, a readonly record struct, carried on each `ModuleStack` frame. The engine reads the running context through `IActivationIdentity.Running`.
- `RunMain` and `CallProgram` push the context with the frame they already pushed.
- A method's frame inherits the running context, and its prologue installs the method's own selector (`__ms.InstallSelector`).
- Every pop restores the activator's context.

The four settable properties, three facade members, the emitted `__nfM` save and restore, and the per-fact saves are deleted. The only writer that has no frame is `DescribeAtMethodActivation`, because §2023:14.9.23.4 GR7d precedes GR7e and the check runs before the method's frame exists. The new `ActivationContextTests` drift test names it as the one exception and fails on any other writer of the running context. The runtime pin was re-measured inside the branch's 35 -> 36 major.

**PB6286: ProgramEmitter has three new owners.** This is a behavior-neutral move. `ProgramEmitter` (915 -> 196 lines) keeps the orchestration. The other members move as follows:
- `ProgramClassEmitter`: the program class and the GLOBAL USE walk.
- `ActivatedFormalEmitter`: the activated half of the §2023:14.2.3 boundary. Its twin is CallEmitter's activating half, and both read `ActivationCrossing`.
- `ModuleRegistrarEmitter`: the registrar, `Main` and `MainUnit`. The registrar now takes the current unit's `CallEmitter` as an argument.

Callers, drift tests (LinkageCarrier, CloseSequence, EcRaiseSelection, InlineEditionComparison, name-comparisons), current docs and a new DESIGN-architecture-review §8.3 row all follow the move. 25 inventory rows were re-sited by `record_verdicts` batches with retirements: GAP stayed 0 -> 0 at 2023 and 1985 and 1123 -> 1123 at 2002, and `audit_witness_loss.py --check` is GREEN. The CodeGen -> Binding tolerated edge row now lists the same three uses as five pairs, admitted by hand in this change.

**PB6247: the route is decided and the count is held.** Deleting the static facade (PB2349) leaves 16 `Values/` files, with 54 uses, no way to reach the engine. §8.3 (7) now states the route. The values layer declares its own raise contract, the engine implements it, and the caller hands it down; the emitted call passes the engine through Cut 3's `RuntimeMembers` handle. `ValuesLayerRaiseDriftTests` holds each file to its measured count until then. The note stays open with `blocked_by: [PB2349]`.

Rows re-verdicted: none. Every note is `process_only`, and the PB6286 re-sites restate verdicts unchanged. The verdict lines of the targeted tests and the FIX gate are in the wave report.

**Review round 1 (finisher).** The review found the merged PB5918 unanswered on two points. D-SWK (a) and DOC-A.1-129
described the old settings readers (a sort limit that is not a size falling back to 128 MiB; the key check read in the
`FileRegistry` constructor); both now state the lazy read inside the activation boundary and the stop, as does `SortMemory`'s
summary. No test ran a program with an unreadable setting: `UnreadableSettingStopsTheRunTests` now runs one per moved reader
(sort memory, key check, the three collation settings) and checks status 1, the abnormal-termination report and no CLR
exception. A mutation that reads the sort limit eagerly fails it. Targeted runs: conformance 18/18 and 7/7, unit 106/106,
RepoDrift 270/270.

