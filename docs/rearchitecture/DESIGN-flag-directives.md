# DESIGN — FLAG-02 / FLAG-14 / FLAG-85 / FLAG-NATIVE-ARITHMETIC migration-flagging directives (§2023:7.3.14 / §2023:7.3.15; §2002:7.2.11 / §2002:7.2.12)

> **Status: IMPLEMENTED (P13 Wave D).** All 17 option-detectors (FLAG-14 b–m, FLAG-02 b–f) + the 2 directive-word
> edition gates are landed; `FlagConformancePass` + the frontend collection + the two frontend-inline options are the
> shipped subsystem. Canonical deep-dive for the `>>FLAG-02` (§2023:7.3.14) and `>>FLAG-14`
> (§2023:7.3.15) migration-incompatibility flagging directives — the ONE shared flagging subsystem (a
> frontend-collected `FlagState`, a dedicated post-bind `FlagConformancePass`, and the two frontend-inline
> option detectors that have no bound residue). Design SSOT for the Wave-D "real FLAG-14/FLAG-02 flagging"
> item and VCR **Table 5** (rows 98, 100–113 + the directive-word rows 11/64/91/96/115). Keep CURRENT
> (describes the compiler as built).

## 0. What the directives are, and the master constraint

Both directives instruct the implementor's **warning mechanism** (each GR1: *"The implementor shall provide a
warning mechanism that flags the incompatibilities potentially affecting existing programs for the selected
option"*) to flag source whose **behavior differs between two editions**:

* `>>FLAG-02` (§2023:7.3.14) — 2002 ↔ 2014 incompatibilities. **Obsolete** in 2023 (§2023:7.3.14.1 NOTE) but still
  recognized and still required to flag.
* `>>FLAG-14` (§2023:7.3.15) — 2014 ↔ 2023 incompatibilities. GR1's NOTE points at **Annex E.2** (*"Substantive
  changes potentially affecting existing programs"*) as the complete change list.

**Master constraint — flagging is DIRECTIVE-driven, not edition-driven.** A flag fires because a `>>FLAG-nn
OPTION ON` directive is in effect at the construct's source position, **regardless of `--std`**, and is
**always a Warning** (a migration aid; it never fails the compile). This is the axis that separates flagging
from edition conformance (`VersionConformancePass`, keyed on `_edition.Year`) and is the reason flagging is a
**separate pass**, not a bolt-on (§2, D1).

### 0.1 Directive syntax (settled from the corrected figure notes — no PDF render needed)

Both general formats (spec figures at §2023:7.3.14.2 / §2023:7.3.15.2) wrap the option list in **§2023:5.2.6.4 choice
indicators** (the `|…|` bars the OCR dropped, restored in the `.md` figure notes):

```
>> FLAG-02  { ALL | { |EC-PROGRAM-EXCEPTIONS | I-O-STATUS-07 | MOVE-TO-SAME-NAME
                       | RANGE-EXCEPTION-FOR-INDEX | TERMINATE-WITH-VARYING| } }  { ON | OFF }
>> FLAG-14  { ALL | { |COMPILE-TIME-ARITHMETIC-EXPRESSIONS | EVALUATE | I-O-DECLARATIVE
                       | I-O-STATUS-04 | I-O-STATUS-07 | NUM-ED-ZERO-FIGCONST | READ-PREVIOUS
                       | REF-MOD-ZERO-LENGTH | VALUE-EDITING | VALUE-FIG-CON-LENGTH | VALUE-ZERO
                       | WRITE-END-OF-PAGE| } }  { ON | OFF }
```

* One directive names **`ALL`** or **one-or-more option words** (each at most once, **any order**; a repeated
  word is a syntax error, COBOL1622, §2023:5.2.6.4), then `ON | OFF`. In BOTH directives the printed format leaves
  `ALL` and `ON` un-underlined (rendered ISO PDF pp. 100 and 102): optional words (§2023:5.2.3), so each is the
  DEFAULT of its braces (§2023:5.2.6.3) and is selected when the other alternative is not written. A bare directive
  is `ALL ON`, a lone `OFF` is `ALL OFF`, a lone option list is `ON`, and `ON`/`OFF` is the last word.
 One parse rule for both directives; only the option vocabulary differs.
* **SR1 (placement, both):** only between clauses outside the procedure division, and between statements
  within it — i.e. a free-standing directive line at a clause/statement boundary.
* **State semantics (GR2/GR3/GR5, both):** default **OFF** for every option (GR5). `ON` is **sticky-forward**
  per option until end-of-compilation-group, an **`ALL … OFF`** (turns off *all* options), or that option's own
  `OFF` (GR2/GR3). This is the same source-line-fold discipline as `>>TURN` / `>>REF-MOD-ZERO-LENGTH`.

### 0.2 Directive-word edition gating (a construct in its own right)

The directive *words* were added at different editions (Annex E.2 item 5 lists `FLAG-14` among the words new to
2023). This gates the DIRECTIVE, distinct from the flagging it drives:

* `>>FLAG-14` — a **2023 introduction** (below 2023 the word is a compilation-variable name, not a directive):
  introduction gate **COBOL0900** below 2023, via `ConstructRegistry.Check` (the `>>REF-MOD-ZERO-LENGTH`
  precedent). New registry construct `Flag14Directive2023`.
* `>>FLAG-02` — introduced with the **2014** standard (it flags 2002↔2014); **obsolete — NOT removed — at 2023**
  (§2023:7.3.14.1 NOTE, PDF-confirmed p.100: *"an obsolete element in this Working Draft … to be deleted from the
  **next** edition"*). Per **§2023:4.2.13** an implementation *shall support* obsolete elements and *shall provide a
  warning mechanism* to flag them — so at 2023 it must still **compile** and carry the **0903 obsolete warning**,
  never a `removedIn`/0902 rejection (that would refuse legal, still-supported source). Registry row
  `flag-02-directive-2014` = `introducedIn:2014, obsoleteIn:2023` (0900 below 2014, clean 2014–2022, 0903 at 2023).
  Recognized-and-flagged even when obsolete — never silently dropped. (F.2, which §2023:4.2.13 says lists obsolete
  elements, does not name FLAG-02 — an ISO gap; the §2023:7.3.14.1 NOTE is the direct authority.)

## 1. The verified census

Every row: the GR4 sub-rule (verbatim-checked), the construct to detect, where it is visible today, and the
implementation increment. `[F]` = frontend-inline (no bound residue); `[B]` = bound/data walk in
`FlagConformancePass`; difficulty and any new infrastructure are noted.

### 1.1 FLAG-14 (§2023:7.3.15.4 GR4 a–m — ALL + 12 options)

| Opt | Construct (GR4) | Visible at | Incr | Notes |
|-----|-----------------|-----------|------|-------|
| a ALL | fan-out to b–m | directive parse | 0 | sets every FLAG-14 option; `ALL OFF` is the GR2 reset |
| b COMPILE-TIME-ARITHMETIC-EXPRESSIONS | a compile-time arithmetic expr with a real operator, at EVERY site §2023:7.3.6.1 lists: the DEFINE / EVALUATE / DISPLAY directive operands, a constant conditional expression, and a CONSTANT entry's arithmetic-expression-1 | `[F]` `DirectiveFragmentScreen.FlagArithmetic` (the directive operands) + `[B]` `FlagConformancePass.VisitConstantEntryBody` (the constant entry) — both ask the ONE predicate `FlagOptions.IsFlaggableCompileTimeArithmetic` | 2 | E.2 item 6. Guard on operator present (sole literal not flagged) |
| c EVALUATE | a `>>EVALUATE` directive with both a WHEN and a WHEN OTHER | `[F]` `LineSelection`'s Evaluate/When frames | 2 | E.2 item 8. NOT the EVALUATE statement |
| d I-O-DECLARATIVE | an INVALID-KEY-capable I-O stmt (WRITE/START/random-READ on a keyed file; REWRITE except on a sequential-organization file or a relative file in sequential access, §2023:14.9.35.3 SR2; DELETE except on a file in sequential access mode, §2023:14.9.10.3 SR2) without INVALID KEY, or a sequential READ without AT END, while a USE INPUT/OUTPUT/I-O/EXTEND declarative is present (only the NOT phrase is without the phrase; the declarative is the element's own or a container's GLOBAL one, §2023:14.9.49.4 GR4) | `[B]` DONE — `VisitRead/Write/Rewrite/Delete/StartStatement` + the element's recorded declaratives' modes (`ProcedureElement.Declaratives`) + the org and access mode of the file the binder resolved (`ResolvedOperands.FileOf`) through `AdmitsInvalidKey` | 4 | E.2 item 19. ⚠ A FLAG, NOT A GATE: §2023:7.3.15.4 GR4d is a normative FLAGGING obligation over Annex E.2's list, so the construct is flagged even though Wise Owl COBOL's own ANSWER for it does NOT vary by edition — the open-mode USE tier runs at 85/2002/2014/2023 alike (VERSION_CHANGE_REFERENCE rows 25/26 are `ref-only`) |
| e I-O-STATUS-04 | a reference testing a FILE STATUS item for `'04'` — a relation (including the abbreviated combined relation `FS = "00" OR "04"`), a level-88 whose VALUE is `'04'`, or an EVALUATE subject/object pair in either order (value or partial-expression object); the other side is what the operand stands for: a literal, a constant-name, a concatenation expression, an integer literal's digits or an ALL literal | `[B]` DONE — `FileStatusFlagRules.cs` (`VisitCondition` / `VisitEvaluateStatement`); the operand is RESOLVED in the current unit's scope and is the reference when it IS (reference identity) a visible file's `FileStatusItem`, or the conditional variable of the level-88 it names | 4 | E.2 item 15 |
| f I-O-STATUS-07 | a reference testing a FILE STATUS item for `'07'` — a relation, or a level-88 whose VALUE is `'07'` | `[B]` DONE — same detector as e (only the literal differs) | 4 | E.2 item 16 |
| g NUM-ED-ZERO-FIGCONST | figurative ZERO in a VALUE clause of a numeric-edited item (a numeric picture with BLANK WHEN ZERO is numeric-edited, §2023:13.18.8.4 GR2) | `[B]` `ValueClauseFlagRules.FlagValue`, for a data description entry (`VisitDataDescriptionEntry`, `DescriptionDemand.ItemOf`) and a report group entry (`VisitReportGroupEntry`, `DescriptionDemand.ReportPictureOf`; §2023:13.18.63.3 SR6) + the bound `Pic` category | 1 | E.2 item 28. **Same predicate as l** — one detector serves both |
| h READ-PREVIOUS | a `READ … PREVIOUS` | `[B]` `BoundKeyedRead` Previous (already matched VCP:200) | 0 | E.2 item 22. The first end-to-end slice |
| i REF-MOD-ZERO-LENGTH | a ref-mod where the `>>REF-MOD-ZERO-LENGTH` directive is **not explicitly** ON/OFF **and** EC-BOUND-REF-MOD is on | `[B]` `RefModPlace` + `OnOffDirectiveState.IsUnspecifiedAt` (tri-state) + TurnState | 3 | E.2 item 23. Reads the tri-state `OnOffDirectiveState.IsUnspecifiedAt` + EC read |
| j VALUE-EDITING | a numeric-edited item whose VALUE is a literal with no editing symbols | `[B]` `FlagValue`: the text the VALUE operand stands for (`DescriptionDemand.ValueTextOf`; a constant-name is its literal) + the bound `Pic` | 1 | E.2 item 29 |
| k VALUE-FIG-CON-LENGTH | a figurative constant in a VALUE clause of an item with no specified length | `[B]` `FlagValue`: the written figurative + the bound item's length (`HasNoSpecifiedLength`; an item of dynamic length has none, §2023:13.18.19.4 GR1) | 1 | E.2 item 11. GR4 spells it `VALUE-FIG-CON-NO-LENTH` (typo); the accepted word is the figure's `VALUE-FIG-CON-LENGTH` |
| l VALUE-ZERO | a numeric-edited item whose VALUE specifies figurative ZERO | `[B]` = same as g | 1 | E.2 item 28. Deduped with g |
| m WRITE-END-OF-PAGE | a WRITE that *allows* END-OF-PAGE (file has LINAGE) but omits the AT EOP phrase — a WRITE with only NOT AT END-OF-PAGE omits it (§2023:14.9.51.3 SR19 names the two phrases separately) | `[B]` `VisitWriteStatement` + File LINAGE, `ConditionalPhrases.Find` (the positive AT END-OF-PAGE phrase) | 1 | E.2 item 19 family (AT-EOP default); GR4 m normative |

### 1.2 FLAG-02 (§2023:7.3.14.4 GR4 a–f — ALL + 5 options)

| Opt | Construct (GR4) | Visible at | Incr | Notes |
|-----|-----------------|-----------|------|-------|
| a ALL | fan-out to b–f | directive parse | 0 | |
| b EC-PROGRAM-EXCEPTIONS | a `>>TURN` for EC-ALL/EC-PROGRAM/EC-PROGRAM-ARG-OMITTED/EC-PROGRAM-NOT-FOUND in a source element (§2023:3.164) that calls any function or invokes any method | `[B]` DONE — `TurnState.DirectiveLinesNaming` (post-walk) + the SOURCE-ELEMENT model (`_elements`) with calls from `VisitFunctionCall`/`VisitInvokeStatement`/`VisitInlineMethodInvocation` and the binder-recorded `DataBindState.ActivationSites` | 4 | GR4 normative (no Annex-E re-item); CALL of a program is NOT a trigger |
| c I-O-STATUS-07 | a CLOSE with WITH NO REWIND or the UNIT phrase | `[B]` `BoundClose` — **needs a NoRewind model bit** (`BoundCloseKind` has ReelUnit but not NoRewind) | 3 | E.2 item 16. `CobolIO.g4 closeOption` already parses both |
| d MOVE-TO-SAME-NAME | a MOVE whose send/receive resolve to the SAME DDE, and (1) the OPERANDS are category alphanumeric-edited (a reference-modified operand is alphanumeric, §2023:8.4.3.3.4 GR6a, or (2) a subordinate OCCURS…DEPENDING whose DEPENDING item is subordinate to that DDE | `[B]` parse-tree visitor + the binder's `ResolvedOperands.ItemOf` (the data item `ReferenceResolver.Identify` identified for each operand node; same-DDE = `ReferenceEquals`) | 3 | GR4 normative (no Annex-E re-item) |
| e RANGE-EXCEPTION-FOR-INDEX | an index-assignment/arithmetic SET whose receiver is an **index-name** (NOT a class-index DATA item — §2023:14.9.39.4 Format-1 GR2b copies it unchanged, no range check), when EC-RANGE-INDEX checking is enabled | `[B]` parse-tree visitor: the binder's `ResolvedOperands.IsIndexName` (`NameResolution.ResolveIndexName`) + `TurnState` | 3 | GR4 normative |
| f TERMINATE-WITH-VARYING | a TERMINATE of a report whose RD contains a VARYING clause | `[B]` `ReportWriterBinder` BindTerminate + ReportModel `Varyings` | 1 | GR4 normative |

## 2. Structural decisions (the singular-pattern end-state)

**D1 — a dedicated `FlagConformancePass`, NOT a bolt-on `VersionConformancePass`.** Flagging is an orthogonal
trigger axis (user directive-state vs `--std`), always Warning, and two of its detectors have no bound-tree home
at all (b, c are frontend-only). Bolting per-case `if (flagState.IsOnAt…)` onto VCP's `GateStatement` switch
would dilute that pass's documented single-responsibility ("sole owner of edition gating", the two-arm
disjointness invariant) and its "one policy = `ConstructRegistry.Check` funnel" identity. `FlagConformancePass`
is a sibling post-bind pass in `WiseOwl.Cobol.Compiler/Validation`, invoked from `CompilationGroupBinder` right after the
`BindPipeline.GroupTail()` loop with `(GroupBindContext, FlagState, sink)`.

**D2 — a PARSE-TREE visitor (the source-line reason), reusing the generated ANTLR base visitor.** The flag fold
is **line-sensitive** (GR2: a flag applies to the text *following* the directive), so every detector needs its
construct's source line. `BoundStatement` does **not** carry a uniform source line — only a handful of nodes hold
a `SourceLine` (for DEBUG-LINE), and e.g. `BoundTerminate` has none — so a bound-tree walk cannot anchor the
fold. The **parse tree** carries `ctx.Start.Line` on every node, and because `FlagDirectiveProcessor` collects
events on the FINAL preprocessed text, those `Start.Line`s are directly comparable to `FlagEvent.Line` (the same
basis TurnState/RefModZeroLength use). Therefore `FlagConformancePass` is a `CobolParserCoreBaseVisitor<object?>`
over `group.Tree` — the SAME traversal mechanism VCP's `ConformanceWalk` uses (the generated, drift-proof visitor; no
bespoke switch — `feedback_path_a_leverage_tooling`). Options whose trigger is **syntactic** (READ PREVIOUS,
CLOSE NO REWIND/UNIT, WRITE-without-EOP, SET-index, the VALUE-clause data options, MOVE shape) are decided from
the parse node directly; options needing a **resolved fact** (TERMINATE's report has a VARYING clause; a WRITE's file has a LINAGE
clause; a MOVE's operands share a DDE; a condition tests a FILE STATUS item) **read what the procedure binder resolved
the operand node to** (`DataBindState.ResolvedOperands`: recorded at the binder's identification steps —
`ReferenceResolver.Identify`, the subscript renderer, `ConditionBinder.ConditionOf`, `NameResolution.ResolveIndexName`,
`FileOperandResolution.ResolveFileWord` / `ResolveRecordName`, `ReportWriterBinder.BindReportNameSeries` — in the name scope the
statement stands in, so qualification, §2023:8.4.6.2.1 visibility and a method's own names, §2023:11.7.4 GR5, are the
binder's by construction) and read the **role off the resolved object** (the `FileModel.Linage`, the
`ReportModel.HasVarying`, a `DataItem` that is reference-equal to a file's `FileStatusItem`). The pass resolves no name
and enters no binder scope: each source element's procedure state (its files and those of its containers for a FILE STATUS
item; its configuration; the OPTIONS paragraph in effect for its body; its own USE declaratives) is the binder's record
too (`ProcedureElement`, keyed by a unit's IDENTIFICATION DIVISION or a method's definition), which the walk enters with
the element. It does not rebuild the unit and method scopes or resolve any operand a second time: a second resolution
misses the scope rules the binder applies. It builds **no name set** either: a spelling shared by an
unrelated item of another program or another group never carries the role.

**D3 — ONE FlagState, ONE FlagOption catalog, ONE directive-line parser, ONE warning.** A single `FlagState`
(`WiseOwl.Cobol.Frontend/Preprocessor`) owns the ONE fold of the toggle events — the last toggle in effect before the
site that `FlagEvent.Affects` the option wins, none ⇒ OFF — asked as `IsOnAt(siteLine, FlagOption)` by the compiler and
as `FlagState.Scan.IsOn(FlagOption)` by the conditional-compilation stage; a single `FlagOption` enum + descriptor table enumerates all 17 real
options across both directives (ALL is a parse-time fan-out, not a stored option); a single `FlagDirectiveLine`
parser splits `>>FLAG-nn [ALL | opt…] {ON|OFF}` into `(FlagDirective, ISet<FlagOption>, bool On)` and is reused
by BOTH collection sites (§3); a single `FlagOptions.Warning(option, where)` builds the warning a flagged construct
draws (code, construct id, message, citation), which both reporters report.

**D4 — TWO collection sites, forced by construct-visibility across pipeline stages (not a fork).**

* **Bound options** (all `[B]` rows) need events **line-anchored to final tokens**, so they are collected
  **post-COPY** by a new `FlagDirectiveProcessor` on the FINAL text (the `>>TURN` / `>>REF-MOD-ZERO-LENGTH`
  stage template; H3 line-count-preserving; introduction-gates the directive word). Its events build the
  compiler-side `FlagState`.
* **Frontend-only options b, c** are CONSUMED by the conditional-compilation stage (pre-COPY) and never reach
  the bound tree, so they MUST be flagged inside `TextManipulationRun`, which already walks every
  `>>` line in order. It tracks FLAG on/off state as it scans (a `FlagState.Scan`, fed by the SAME
  `FlagDirectiveLine` parser and folded by the SAME `FlagState` fold) and reports b/c inline through the
  `DiagnosticBag` with the SAME `FlagOptions.Warning`.

Both sites reuse the ONE parser + ONE FlagOption catalog. The `>>FLAG` lines survive the CC stage via a
`leaveFlagDirectives` arm (mirroring `leaveTurnDirectives`), so the post-COPY `FlagDirectiveProcessor` collects
and blanks them. **Copybook-internal `>>FLAG` directives ride the CC-in-COPY fix** (§2023:7.2.1; a separate Wave-D
item) — a documented limitation shared by every copybook-internal directive today, not specific to FLAG.

**D5 — diagnostics: two catalog codes, per-option identity.** Two Warning descriptors —
`Flag02Warning` (**COBOL1620**) and `Flag14Warning` (**COBOL1621**) — are the channel; each emitted
`EditionDiagnostic` carries the **per-option** `ConstructId` (suppress-key), `Message` (naming the option + the
behavior change), and `Citation` (the exact `§2023:7.3.1x.4 GR4 <letter>` + Annex-E item). This gives per-option
citation precision and suppressibility while keeping the band to two codes (the reflected `All` auto-lists them). Severity is hard-coded
`DiagnosticSeverity.Warning` (NOT `EditionSeverityPolicy`, which is edition-derived).

**D6 — VCR anchoring.** The directive-WORD rows (11/64/91/96/115) anchor to the new `constructs/` rows
`Flag14Directive2023` / `Flag02DirectiveObsolete2023` (`<!-- gate:… -->`, genuine edition gates). The per-OPTION
rows (98, 100–113) are directive-driven, not edition gates, so they carry `<!-- ref-only -->` pointing at
`FlagConformancePass` once their detector lands (do NOT invent a
`constructs/` edition row for a non-edition-gated behavior).

## 3. The three seams (each an exact copy of a proven template)

1. **COLLECT** — `record FlagEvent(int Line, FlagDirective Which, bool On, IReadOnlyList<FlagOption> Options)`
   (Options empty ⇒ ALL). New `FlagDirectiveProcessor` (`WiseOwl.Cobol.Frontend/Preprocessor`), a line-by-line
   clone of `RefModZeroLengthDirectiveProcessor` (blank-not-delete, H3-preserving). ⛔ The introduction gate is
   NOT here: every directive's edition check is made at the ONE point
   `TextManipulationRun` recognizes a `>>` word, so this stage takes no dialect at all and
   `flag-02-directive-2014` / `flag-14-directive-2023` gate through their `directiveWords`. Wired by
   `TextStages.LeftDirectives` (which answers only WHICH STAGE OWNS THE LINE; FLAG-02/14 are catalog rows either
   way, so legacy callers still consume them) and a new stage call in `TextStages.Preprocess` after the
   REF-MOD-ZERO-LENGTH stage, exposing `FrontendResult.Directives.FlagEvents`. The frontend-only b/c flags are emitted here-adjacent
   inside `TextManipulationRun` from its own in-scan `FlagState.Scan`.
2. **THREAD + FOLD** — `FlagState` (`WiseOwl.Cobol.Frontend/Preprocessor`): `Build(events)` + `IsOnAt(int siteLine,
   FlagOption)` folding "last toggle strictly before the site wins, default OFF" per option, with ALL fan-out
   and `ALL OFF` reset. Threaded `parsed.Directives` (the ONE `DirectiveResults` record) →
   `CompilerDriver` (`new CompilationGroupBinder().Bind(tree, edition, parsed.Directives, …)`) →
   `CompilationGroupBinder` (`FlagState.Build(flagEvents)`), carried on `BindSession` alongside `RefModZeroLength`.
3. **EMIT** — `FlagConformancePass.Run(group, flagState, sink)` invoked right after `VersionConformancePass.Run`
   in `CompilationGroupBinder`, per-option detector methods emitting
   `sink.Report(FlagOptions.Warning(option, where))` gated by
   `flagState.IsOnAt(node.Line, option)`.

## 4. Increment plan (one option or group at a time, each with its conformance test)

* **Incr 0 — CORE + first slice (both directives, both codes, purely syntactic).** `FlagOption`/`FlagDirective`
  + option catalog; `FlagDirectiveLine` parser; `FlagEvent` + `FlagDirectiveProcessor` (+ `leaveFlagDirectives`
  wiring + `Frontend.FlagEvents`); `FlagState`; thread through the drivers; `FlagConformancePass` (the ANTLR
  parse-tree visitor) with two syntactic detectors — **FLAG-14 h READ-PREVIOUS** (`readDirection().PREVIOUS()`)
  and **FLAG-02 c I-O-STATUS-07** (`closeOption` = `UNIT` or `NO REWIND`; parse-visible, so NO `BoundClose`
  model change is needed — a simplification over the original Incr-3 plan). Catalog 1620 (Flag02Warning) + 1621
  (Flag14Warning), both exercised. Goldens: `>>FLAG-14 READ-PREVIOUS ON` + a READ PREVIOUS ⇒ warning (OFF ⇒
  none); `>>FLAG-02 I-O-STATUS-07 ON` + a CLOSE WITH NO REWIND ⇒ warning. Directive-word introduction gate +
  `constructs/` rows land here too (or the immediately-following Incr 0b if kept tight).
* **Incr 1 — the data/VALUE + report/WRITE options** (parse arm + resolved lookups), delivered as sub-increments:
  * **1a (DONE)** g NUM-ED-ZERO-FIGCONST + l VALUE-ZERO — `FlagValue`; numeric-edited is the bound
    item's PICTURE category (`DataItem.Pic`, which the binder analyzed with the entry's BLANK WHEN ZERO, the unit's CURRENCY
    SIGN set and DECIMAL-POINT IS COMMA); figurative ZERO via `FirstDescendant<FigurativeConstantContext>` of the written
    VALUE clause.
  * **1c (DONE)** m WRITE-END-OF-PAGE (WRITE + `FileModel.Linage` + no AT END-OF-PAGE phrase in its `conditionalPhrases`) + FLAG-02 f
    TERMINATE-WITH-VARYING (TERMINATE + a report whose fields carry `Varyings`) — scope-exact: the
    WRITE's record-name (qualified or not) or `FILE file-name` is the file the binder resolved it to
    (`FileOperandResolution.ResolveRecordName` / `ResolveFileWord`: the element's own files, then its containers' GLOBAL ones,
    §2023:13.18.27.4 GR1; a method's are its FACTORY or OBJECT half's, kb/Work PB5932), and each TERMINATE report-name the
    report the binder resolved it to; `Run` builds no lookup.
  * **1b (DONE for j)** j VALUE-EDITING — a numeric-edited VALUE that is a LITERAL (not figurative) with no
    editing symbols (§2023:13.18.63.3 SR6/SR11 + E.2 item 29: numeric literals get editing auto-supplied, alphanumeric/
    national literals now require it). The literal is read as its VALUE (`CobolLiteral.Decode`, the one literal
    decoder: a doubled delimiter is one character, `X"2E"` is `.`). "Editing symbols" scanned via the unambiguous insertion set
    `{space / , . + - $ *}` + trailing CR/DB; `0`/`B` insertions are a documented rare false-negative.
  * **1b (DONE) k VALUE-FIG-CON-LENGTH** — a figurative-constant VALUE (any figurative, via
    `FirstDescendant<FigurativeConstantContext>`) on a data item with **no specified length** (§2023:7.3.15.4 GR4 k;
    E.2 item 11). k reaches ANY item (not just numeric-edited); g/l/j remain numeric-edited-gated.
  * **The description is the binder's.** Every data-description fact these detectors ask (the category, the length, the
    group-ness) is read off the item the data binder bound the entry to (`DescriptionDemand.ItemOf`), the COMPLETED
    description: a TYPE clause expanded (§2023:13.18.57.4 GR1), a group's USAGE applied to its elementary items
    (§2023:13.18.60.4 GR1), the PICTURE the VALUE clause implies (§2023:13.16.3 SR9). Only the VALUE clause, the flaggable
    syntax that anchors the line, is read from the parse. "No specified length" (`HasNoSpecifiedLength`) is: no
    subordinates (a group has its subordinates' length), and no PICTURE, or only the one the VALUE implies. A PICTURE
    the binder synthesized from a picture-less USAGE (§2023:13.16.3 SR8: binary-long, float-short, index, …) specifies the
    usage's length; USAGE DISPLAY or NATIONAL alone specifies none. An entry that bound no item (66, 88, malformed) is not
    flagged. The pass reads no clause and makes no `PictureAnalyzer` call.
* **Incr 2 (DONE)** the frontend-inline options b COMPILE-TIME-ARITHMETIC-EXPRESSIONS + c EVALUATE, emitted in
  `TextManipulationRun` (these are consumed at the CC stage, never reach the bound tree). A
  `FlagState.Scan` tracks FLAG-14 ON/OFF as the stage scans (still leaving the >>FLAG line for the post-COPY
  bound-option `FlagState`); `DirectiveDiag.FlagWarning` reports the same `FlagOptions.Warning` as
  `FlagConformancePass`. c: the `Frame` records `>>WHEN`/`>>WHEN OTHER` presence, flagged at `>>END-EVALUATE`. b:
  `EvaluateOperandText`/`EvaluateCceText` call `diag.FlagArithmetic` on the parsed fragment (a real addOp/mulOp,
  evaluated context only).
* **Incr 3 — the state-coupled options (COMPLETE).**
  * **i REF-MOD-ZERO-LENGTH** — tri-state `OnOffDirectiveState.IsUnspecifiedAt` + EC-BOUND-REF-MOD `TurnState` read.
  * **d MOVE-TO-SAME-NAME** — same-DDE by **exact `ReferenceEquals`** of the data items the binder identified for the
    each pair it moved (`ResolvedOperands.PairsOf`; a MOVE CORRESPONDING is one MOVE for each pair), then (1) alphanumeric-edited
    `{ Category: PicCategory.Alphanumeric, EditMask: not null }` (there is **no** `PicCategory.AlphanumericEdited`
    member) or (2) `RecordTree.OdoTableBeneath(item) is { OccursSpec.Depending: {} dep } && OdoModel.IsWithin(dep, item)`.
    Both MOVE forms; a literal/function sender is skipped. Scope-exact because the binder resolved each operand in the
    name scope its statement stands in.
  * **e RANGE-EXCEPTION-FOR-INDEX** — `VisitSetToStatement` (a Format-1-shaped SET: an arithmetic sender and no ADDRESS phrase) +
    `VisitSetIndexStatement` (Format 2) flag once when the binder resolved a receiver as an INDEXED BY **index-name**
    (`ResolvedOperands.IsIndexName`, recorded by `NameResolution.ResolveIndexName`) AND `_turn.Enabled("EC-RANGE-INDEX", null, line)`.
    **⛔ Only an index-NAME receiver range-checks:** §2023:14.9.39.4 Format-1 **GR2b** copies a class-index DATA item
    (USAGE INDEX) receiver UNCHANGED (no EC-RANGE-INDEX), and Format-2 GR4a checks only index-name-3 — so a USAGE
    INDEX data-item receiver is **NOT** flagged (matching only `IndexFields` names realizes this exactly, and the
    shared SET grammar's pointer / capacity / dynamic-length / object receivers are intrinsically excluded).
  * **Scope note (d/e):** an OO **METHOD body**'s operands are the ones the binder resolved through the method's own name
    scope over its class half's forest, and its procedure state is the method's own over that half's files
    (a FACTORY or OBJECT declares files too; kb/Work PB5932): `OoDriver.RecordMethodElements` records it keyed by the method's
    definition. A contained program has its own state, which `ProcedureBindPass.BindUnitProcedure` records keyed by its
    IDENTIFICATION DIVISION node, the one node a contained program shares with the synthetic `programUnit` its binder is
    built over (`SourceUnitForest.Reparent` adopts the children).
* **Incr 4 — the new-analysis options.**
  * **e/f I-O-STATUS-04/07 (DONE)** — one shared detector (`FileStatusFlagRules.cs`) flags a reference to
    a FILE-STATUS item that tests for '04'/'07', in every place a condition compares: a **relation** (a
    `comparisonExpression` with 2 `comparisonOperand`s + a `comparisonOperator`, the FILE-STATUS item on either side
    and '04'/'07' on the other, read as the literal the condition binder recorded for the operand,
    `ResolvedOperands.LiteralOf`); an **abbreviated combined relation** (`FS = "00" OR "04"`,
    `AND NOT = "04"` — §2023:8.8.4.12.4 GR1 inserts the last preceding stated subject; the scan reads the subject the
    condition binder inserted before the object, `ResolvedOperands.InsertedSubjectOf`, and carries none of its own); a
    bare **level-88 condition-name** (the one the condition binder resolved, `ConditionBinder.ConditionOf`; an ambiguous
    reference names none) one of whose values, or a bound of whose ranges, DECODES (`CobolLiteral.Decode`;
    `X"3034"` is '04', `"0'4"` is three characters) to '04'/'07' and whose conditional variable is the FILE-STATUS
    item; and an **EVALUATE** selection subject/object pair (§2023:14.9.13.3 SR2 pairs them by position, SR8 reads a
    partial expression as preceded by its subject). A range tests for each of its two bounds
    (`"04" THRU "07"`, in a level-88 or a WHEN); one that only holds the status between them (`WHEN "00" THRU "09"`) is not a
    test FOR it: its membership depends on the collating sequence. The role is read off the RESOLVED
    operand, scope-exact like d/e (there is no group-wide name set): a data
    reference is the item the binder identified (qualifiers honoured) and is flagged only when the item IS some file's
    `FileStatusItem` in the current unit or a containing program. Operand navigation reuses the canonical
    `SoleOperand.DataRef` (a lone reference, not an expression) + `valueOperand().nonNumericLiteral()`
    (an alphanumeric, hexadecimal or national literal) — no bespoke tree walk (`feedback_path_a_leverage_tooling`).
  * **d I-O-DECLARATIVE (DONE)** — two rules: (1) a statement that CAN be specified with an INVALID KEY phrase
    (`AdmitsInvalidKey`: WRITE/START or a random READ on a KEYED file — Organization RELATIVE/INDEXED, the only ones
    that raise an invalid-key condition; REWRITE unless the file is relative in sequential access mode,
    §2023:14.9.35.3 SR2; DELETE unless the file is in sequential access mode, §2023:14.9.10.3 SR2)
    lacking its INVALID KEY phrase, when the unit has ANY open-mode USE declarative; (2) an AT-END-capable READ (a
    sequential retrieval — a NEXT/PREVIOUS direction, or AccessMode Sequential) lacking AT END, when the unit has an
    INPUT or I-O declarative. The modes are read from the BOUND model (`BoundDeclarative.Mode`, a
    `FileOpenMode`; null for a file-name / Format-3/4 declarative, which GR4 d does not consider) from
    the element's recorded procedure state (`ProcedureElement.Declaratives`): a program unit's (`unit.Bound.Declaratives` and its containers' GLOBAL ones), a
    method's own (its half's `BoundProgram.Methods[i].Declaratives`, §2023:14.2.2 SR10 admits them in a method; kb/Work
    PB5932), entered with the element and restored on exit (order-independent, so it never depends on the declaratives
    preceding the body). Each statement's file is the one the binder resolved its operand to (WRITE/REWRITE's record-name
    through `ResolveRecordName`). A file that does not resolve stays unflagged.
  * **FLAG-02 b EC-PROGRAM-EXCEPTIONS (DONE)** — a `>>TURN` for an EC-PROGRAM-family exception (EC-ALL, EC-PROGRAM,
    EC-PROGRAM-ARG-OMITTED, EC-PROGRAM-NOT-FOUND) is flagged when its **source element** (§2023:3.164: a source unit
    excluding its contained source units — a program, a function, a contained program, a class, an interface, a
    method) **calls a function** (a `functionCall` node, a keyword-omitted function-identifier §2023:8.4.3.2.3 SR2, a
    function inside a subscript) or **invokes a method** (an `invokeStatement` / `inlineMethodInvocation` / a property
    reference §2023:8.4.3.9, whose accessor is a method) — a CALL of a program is deliberately NOT a trigger (GR4 b names
    only function and method). The activations with no syntactic marker are not re-derived from syntax: the BINDER
    records them where it decides them (`DataBindState.ActivationSites`, identity-keyed parse nodes and subscript
    tokens; sites `IntrinsicBinder.KeywordOmittedFunction`, `PositionBinder.IsFunctionBearing`,
    `ObjectPropertyResolver.ResolveObjectProperty`) and the pass reads that fact back. Because it flags a DIRECTIVE (a frontend `>>TURN`,
    not a parse node), it runs POST-walk: `TurnState.DirectiveLinesNaming` exposes the `>>TURN` lines naming any
    family name (ON/OFF alike; the raw events store the canonical name as-written, so a level-2 `EC-PROGRAM` matches
    without expansion); the walk opens a `SourceElement` (its own line span + whether it calls/invokes) per source unit
    and `SourceElementOf` maps each directive line to the INNERMOST element whose span contains it — a directive before
    an element's IDENTIFICATION DIVISION belongs to the element that follows (§2023:7.3.25.4 GR6: a TURN governs the statements
    that follow). Each qualifying directive is flagged AT ITS OWN LINE (`FlagAtLine`), so two directives are two
    located warnings.
  All 17 option-detectors are landed — the subsystem is COMPLETE. Wave I merges with the rest of the Wave-D work.

## 5. Testing

Every option has a positive golden (ON ⇒ the warning).
Because flagging is a Warning (never fatal), a golden asserts on stderr/warning text, not exit code. The
GnuCOBOL differential is a triage
net (flagging adds warnings, never rejects — expect zero accept/reject flips).

## 6. FLAG-85 and FLAG-NATIVE-ARITHMETIC (§2002:7.2.11 / §2002:7.2.12)

The two COBOL-2002 directives (obsolete in 2014, removed in 2023 by Annex E.2 item 21 — rows `flag-85-directive-window` and
`flag-native-arithmetic-directive-window`) ride the SAME three seams as FLAG-02 / FLAG-14: they are two more values of
`FlagDirective`, their options two more groups of `FlagOption`, and `FlagDirectiveProcessor` / `FlagState` /
`FlagConformancePass` serve them with no second mechanism. The 2023 text carries no general format for either, so the
operand grammar is the 2002 one (rendered PDF p.71 and p.73): `>> FLAG-85 { ALL | |option…| } { ON | OFF }` (ALL and ON
un-underlined, hence the defaults, §2002:5.1.5.2) and `>> FLAG-NATIVE-ARITHMETIC { ON | OFF }` (no option brace: any word
but ON/OFF is COBOL1622). Both rows are `directiveOperand.form = stage` (owner `FlagDirectiveProcessor`, so the omitted-branch
check of `StageOperandChecks` applies) and carry `directivePlacement` (SR1, between clauses / between statements). One
directive-word table (`FlagDirectiveLine.DirectiveWord / OfWord / Row / FormatCitation / WarningCode / ConstructId`) replaces
the two-valued tests the FLAG-02/14 code carried. Two warning codes, one per directive as before: COBOL7390 (FLAG-85) and
COBOL7391 (FLAG-NATIVE-ARITHMETIC); a flagged construct is always a Warning.

The detectors are `Flag85Rules` and, for FLAG-NATIVE-ARITHMETIC, `NativeArithmeticFlagRules`, which the one walk (`FlagConformancePass`) asks, each a parse-node test or a resolved-item test
through the unit's name scope (never a spelling match):

| Option | Construct (§2002:7.2.11.3 GR4) | Test |
|---|---|---|
| b CORRESPONDING | ADD / MOVE / SUBTRACT CORRESPONDING, "subscripting with other than a constant … on any of the operands" | a `subscriptItem` of a dataReference of the statement that is not an integer literal (ALL, an identifier, an index-name expression) |
| c DE-EDITING | a de-editing MOVE (§2002:14.8.24.3 GR3) | a pair (`PairsOf`) whose sending operand is numeric-edited and whose receiver is numeric or numeric-edited |
| d DIVIDE | DIVIDE … REMAINDER, unsigned quotient, signed divisor or dividend | the GIVING item's `PicInfo.HoldsSign` is false and another operand's is true, or it is a numeric or integer function (§2002:15.1 GR4) |
| e FUNCTION-ARGUMENT | FUNCTION RANDOM followed by a parenthesized expression, as an argument of a multi-arithmetic-argument function | RANDOM with an argument list whose nearest enclosing reference is an intrinsic function whose `IntrinsicCatalog` row takes two or more numeric arguments |
| f MOVE | an alphanumeric literal or data item of more than 31 characters moved to a numeric item | a pair whose sending operand is alphanumeric and can have more than 31 characters (`OperandWidth.GreatestWidth`) and whose receiver is numeric |
| g NUMVAL | NUMVAL and NUMVAL-C | the intrinsic function the reference names |
| h SET | a condition-setting SET that references a variable-length group item | the condition-name's conditional variable (`Condition88.Parent`) is a group holding an OCCURS DEPENDING table |
| i, j STANDARD-1 / -2 | the ALPHABET clause that specifies it | the `alphabetDefinition` token |
| k ZERO-LENGTH | a READ that could return a zero-length item; any statement referencing a data item that could be zero-length | `FileModel.VaryMin == 0`; `DataItem.MinimumLengthIsZero` (the first half of §2023:8.5.4) of the referenced item, of a condition-name's variable or of a corresponding item, or a function value that can be empty (`OperandWidth.CanBeZeroLength`); once per statement |

⛔ **One reading of a reference and of an operand.** Every written reference (a function call, a data reference, an inline method invocation) reaches
the options through `FlagConformancePass.FlagReference`, which asks what the binder resolved the node to: `ResolvedOperands.OperandItemOf` for an item,
`IntrinsicReferenceOf` for a function (with or without the word FUNCTION, §2002:8.4.2.2.2 SR2). The operands of a MOVE are the pairs the binder moved
(`PairsOf`), so a reference-modified operand has its own length and category and a CORRESPONDING phrase is one statement for each pair. No detector
reads a function's spelling or an operand's shape. A length only the run time knows counts at the most it can be, because the directive flags what is
"potentially affecting existing programs" (§2002:7.2.11.3 GR1).

FLAG-NATIVE-ARITHMETIC (§2002:7.2.12.3 GR2–GR4): under `ARITHMETIC IS STANDARD` (any standard mode, the unit's or the
method's own OPTIONS paragraph) an arithmetic statement, a report SUM clause or an arithmetic expression with an operator
(outermost only) whose operand is described with usage binary-char/-short/-long/-double or float-short/-long/-extended
(COMP-1 / COMP-2 included) is flagged (§2002:8.8.1.3); under native arithmetic nothing is (GR4). The rule is
`NativeArithmeticOperations`, which the binder asks too when it decides the arithmetic of a statement; both give it their facts through `IOperandFacts`.
An ADD or SUBTRACT CORRESPONDING is flagged when one of its pairs uses native arithmetic (`PairUsesNativeArithmetic`).

`DirectiveStateRegistry` carries both rows through `FlagDirectiveProcessor` / `FlagEvents`. PUSH and POP exist only at 2023
and both directives were removed there, so no source holds a PUSH and one of them; `DirectiveStateStackTests` drives the
stack over the stage's events directly for the two rows.
