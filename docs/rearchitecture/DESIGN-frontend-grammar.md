# DESIGN — Target Frontend & Grammar Architecture

Status: DESIGN — substantially implemented. The dead-grammar/JSON-XML deletions, the single-sourced
context-sensitive word set, the shared-lowest `WiseOwl.Cobol.Editions` registry, and the one `VersionConformancePass`
edition gate are all in the tree; the §8 questions are resolved as decided. Remaining frontend work: completing the
`Cst/` read discipline (§3.7: extension members on the generated contexts, which the binder reads through
`frontend.parse`, DESIGN-architecture-review §8.1; kb/Work PB2731), the D10 SUBSCRIPT-mode removal (§9, scheduled for
PHASE 15), and the residual preprocessor namespace / `using Core =` alias cleanup.
Scope: `src/WiseOwl.Cobol.Frontend/**` — the ANTLR lexer/parser grammars (`Grammar/**/*.g4`), the hand-written
preprocessor (`Preprocessor/`), the parse-stage machinery (`Parsing/`), the diagnostics model
(`Diagnostics/`), the generated-parser build (`Invoke-Antlr4CSharp.ps1` + the csproj's
`EnsureGeneratedFiles` target), and the frontend's contract to its ONE consumer, the `WiseOwl.Cobol.Compiler` binder.

This document is the decision-complete target for the frontend. It is a companion to
`docs/rearchitecture/DESIGN-edition-framework.md` (the edition/version framework — this doc owns the
parse-time construct-id ANNOTATION and defers the registry to that doc; edition GATING itself lives in the
`VersionConformancePass`, `docs/rearchitecture/DESIGN-version-conformance-pipeline.md`) and to the binder
rearchitecture docs (which own the parse-tree *consumption* side; this doc specifies the façade the binder
consumes).

> **This is a SUPERSET grammar.** It recognises the union of all editions — there are no edition `{isXXXX()}?` gates;
> every construct parses at every `--std`. Each version-gated rule carries a committed-match construct-id ANNOTATION (a
> parse *action*, not a speculative gating predicate — which would be evaluated speculatively during a failing parse),
> while version NUMBERS stay single-sourced in `constructs/`. Edition gating lives entirely in ONE
> `VersionConformancePass` over the bound tree (parse → edition-agnostic bind → VersionConformancePass → emit-if-clean →
> backend); there is no `ReservedWordEditionHints`. Full design:
> `docs/rearchitecture/DESIGN-version-conformance-pipeline.md`.

---

## 0. Hard invariants this design upholds

1. **Typed-native only** — the frontend produces a *syntactic* parse tree; it never touches storage form. No
   change here can regress the byte invariant. (Unaffected but stated for completeness.)
2. **Spec-first** — every gate, token, and severity cites ISO/IEC 1989:2023 (`specs/ISO_COBOL_2023.md`). The
   canonical construct/edition metadata is `tests/version-matrix/constructs/` +
   `tests/version-matrix/reserved-words.json`; the frontend must consume that single source, never a copy.
3. **Battery green throughout** — the FULL battery (greenfield conformance + unit + repo-drift + characterization + the
   NIST legacy guard; current counts live in the plan's STATUS banner) stays
   green at *every* step. The migration in §5 is a sequence of individually-green commits; no big-bang except
   the sanctioned G8 namespace rename, which this design brings forward where it is free.
4. **Singular pattern** — ONE source of truth for the context-sensitive word set (today triplicated), ONE
   edition-gating mechanism (the `VersionConformancePass` over the bound tree), ONE diagnostic type end-to-end.
5. **Four editions in one** — ONE superset grammar (no edition predicates; each version-gated rule carries a
   committed-match construct-id annotation), validated by the VERSION TEST MATRIX. Edition gating is the single
   `VersionConformancePass` over the bound tree, not parse-time predicates — the one-grammar approach kept (correct and
   cheap), with both the duplication and the scattered gating removed. *(`DESIGN-version-conformance-pipeline.md`.)*
6. **JSON/XML are non-ISO** — 0 spec occurrences; they are deleted from the live grammar (§4).
7. **⛔ THE REPETITION ARITY IS THE GENERAL FORMAT'S, NEVER A CONVENIENCE.** A rule may parse a SUPERSET of the
   operand *shapes* the standard admits (the parse-wide/bind-narrow doctrine) — it may **not** invent a
   REPETITION the general format does not print. A loop the standard never licensed cannot accept new legal
   source; all it can do is give the parser a second, wrong way to read source that is already legal.
   **Worked example (PB45).** `evaluateWhenGroup : NOT? evaluateWhenItem+` against §2023:14.9.13.2's
   `{ { WHEN selection-object [ ALSO selection-object ] … } … }`, where objects repeat ONLY through ALSO. The
   spare `+` let the parser PEEL a function's argument list off it — `WHEN FUNCTION SQRT(X) > 1` parsed as the
   two objects `FUNCTION SQRT` and `(X) > 1`, because `functionCall`'s argument list is optional and
   `primaryExpression` has a `LPAREN arithmeticExpression RPAREN` alternative. It compiled clean and threw at run
   time. ⚠ **The hazard is ANTLR's first-*viable*-alternative rule, not its first-alternative rule**: where both
   readings are viable the greedy one wins (measured: `DISPLAY`, `STRING`, `INSPECT`, nested function arguments
   and multi-operand `ADD` never peeled), so the peel appears only where the correct reading is NOT viable — which
   is precisely where it is hardest to notice. ⚠ And the binder had invented an uncited semantics ("additional
   items AND in") to give the spare loop a meaning, so the misparse had somewhere to land.
   **The check, when writing or reviewing any `+`/`*` in a statement rule: point at the `…` in the printed general
   format that licenses it, and at the separator it repeats over.** If there is no `…`, there is no loop. A
   PHASE-13 research artifact had already flagged this exact rule as a first-alternative hazard
   (`evidence/PHASE-13-grammar-batch-research.json`) and nothing acted on it — findings live in `kb/Work/`, not in
   evidence files.
8. **⛔ THE OPTIONALITY IS THE GENERAL FORMAT'S TOO — AND WHERE THE GRAMMAR STAYS PERMISSIVE, THE BINDER OWES A
   NAMED SCREEN.** Invariant 7's mirror. ISO §2023:5.2.6.2 makes BRACKETS the only convention that lets a portion of
   a general format be omitted, and §2023:5.2.2 makes an underlined keyword required subject to those conventions —
   so a phrase printed on its own line with no brackets is MANDATORY, and writing it `phrase?` in the grammar
   under-rejects. That is the **falsely-permissive twin of the OCR's falsely-restrictive bias**: the
   transcription's diagrams were lossy toward *rejecting* legal source (CLAUDE.md rule 1), and a grammar written
   from a lossy diagram fails the other way just as silently.
   **The decision (kb/Work PB350, 2026-09-05): such a phrase is enforced at BIND time, not by requiring it in
   the grammar.** `StatementValidation.ScreenOmittedRequiredPhrase` → `DiagnosticCatalog.FormatRequiredPhraseOmitted`
   (COBOL1850), the mirror of the forbidden-phrase screen `ScreenForbiddenPhrase`/COBOL1720 — one
   descriptor carrying the SHAPE, each call site quoting its own §. Two reasons, and they generalize:
   a bind-time diagnostic NAMES the omitted phrase, the statement and the clause where an ANTLR parse error can
   only report an unexpected token; and the screen can be placed AFTER the binder has normalized the parse
   tree's shape away, so ONE test covers every grammar arm.
   **Worked example (PB350).** §2023:14.9.34.2 prints RETURN's `AT END imperative-statement-1` unbracketed between a
   bracketed `[ NOT AT END … ]` and `[ END-RETURN ]` (rendered from the printed page, folio 708). The grammar
   wrote RETURN's phrases optional (today the shared `conditionalPhrases`, §3.16, which matches empty), so a RETURN
   with no AT END compiled at all four editions and, at end of data, control fell THROUGH the
   statement onto a record area §2023:14.9.34.4 GR3 leaves undefined — a loop written on RETURN could never terminate
   from the statement. The screen tests `atEnd is null` after `PhraseBlocks.Bind` has bound each phrase by its role,
   which covers every spelling; testing for "no phrase written" would have left the NOT-only spelling compiling (the
   two-arm dispatch with one arm fixed). ⚠ READ is NOT the same case: §2023:14.9.30.2 prints READ's AT END / NOT AT END pair inside
   brackets WITH choice indicators, which §2023:5.2.6.4 reads as "zero or more", so there the phrase really is
   optional. The asymmetry is why the two pages are measured separately.
   **The check, when writing or reviewing any `?` on a statement PHRASE rule: point at the brackets in the
   printed general format that license it.** If the line is unbracketed, the phrase is required and owes a
   screen. `RequiredFormatPhraseDriftTests` re-derives the whole set from the transcription — today RETURN's AT
   END (screened) and SEARCH's WHEN (already `+` in the grammar) — so a transcription repair or a new format
   fails until its phrase is screened or adjudicated.
9. **⛔ A PREFIX STANDS ON THE ALTERNATIVES THAT PRINT IT — NEVER HOISTED OVER AN ALTERNATIVE THAT OWNS THE SAME
   WORD.** Invariants 7 and 8 bound a rule's repetition and optionality; this one bounds its *factoring*. Lifting a
   bracketed word the format prints on SOME alternatives out in front of the whole brace (`NOT? item` over
   `item : a | b | condition`) is not a harmless superset when another alternative can itself begin with that word:
   ANTLR enters a greedy `?` whenever both readings are viable, so the hoisted prefix takes the word from the
   alternative that owns it, and the parse tree hands the binder a different program. The parse-wide/bind-narrow
   doctrine licenses superset operand SHAPES; it never licenses moving a token from one construct to another.
   **Worked example (kb/Work PB2722).** §2023:14.9.13.2's selection object prints `[ NOT ]` on five alternatives only —
   the figure note: "The bracketed `NOT` applies only to the first five alternatives, exactly as stacked" — while
   condition-2 owns the NOT of a negated condition (§2023:8.8.4.10.1) and partial-expression-1 the NOT of its relational
   operator or class / sign condition (§2023:14.9.13.3 SR5). The grammar was `evaluateWhenGroup : NOT? evaluateWhenItem`,
   so `EVALUATE TRUE WHEN NOT A > B AND A > B` bound as NOT (A > B AND A > B) — the opposite of §2023:8.8.4.11.3's
   precedence — and `EVALUATE X WHEN NOT > 5 AND < 2` likewise: clean compiles, wrong arm selected. The words the
   format prints WITHOUT the prefix (ANY, TRUE, FALSE) took it silently too. `evaluateWhenItem` now writes `NOT?` on
   each alternative that prints it, and on the two words only as invariant 8's parse-wide half of a named screen
   (COBOL3710); `EvaluateSelectionObjectArityDriftTests` pins which alternatives carry it.
   **The check, when writing or reviewing a `?`-prefix in front of a sub-rule: can any alternative of that sub-rule
   begin with the same token?** If so, the prefix belongs on the alternatives, not in front of the rule.

---

## 1. Current problems (grounded in the survey + code)

Evidence is cited to file:line as verified in the tree.

### 1.1 Dead and mislabeled grammar files
Five top-level `.g4` files are **neither generated nor referenced** by any C#, csproj, or build script
(`grep` over `src/**` for their names hits only the files themselves and the `obj/antlr-lib` staging copy):
`Grammar/CobolDialect.g4` (105 loc), `Grammar/CobolParserGenerics.g4` (101), `Grammar/CobolParserJsonXml.g4`
(118), `Grammar/CobolParserOO.g4` (160), `Grammar/CobolPreprocessor.g4` (98). `CobolParserOO.g4` /
`CobolPreprocessor.g4` are stale duplicates of live code (`Core/CobolOO.g4`, the hand-written
`Preprocessor/`). They mislead every reader about what actually compiles and inflate the grammar surface a
maintainer must reason about.

### 1.2 Non-ISO JSON/XML inside a LIVE imported fragment
`Core/CobolExtensionsJsonXml.g4` is imported by `CobolParserCore.g4` (line 17) and its `jsonStatement` /
`xmlStatement` are wired into the `statement` rule under `{is2014()}?` gates
(`CobolParserCore.g4:716-717`). JSON/XML have **0 occurrences in the ISO spec** — a hard-invariant violation
that they sit in a live fragment and a live dispatch arm. The same fragment ALSO holds
`inlineMethodInvocationStatement` (at the time believed to be a real 2023 OO construct) — so the fragment
was mis-named: 90% dead-non-ISO and 10% live-OO. That surviving rule turned out to be a THIRD kind of
wrong: it matched `dataReference ( argumentList )` as a STATEMENT, a shape ISO defines nowhere, while the
real §2023:8.4.3.4 construct — the §2023:8.4.3.1.2 Format 4 IDENTIFIER, led by the §2023:8.7.4 `::` invocation operator
— had no surface at all. It is now `inlineMethodInvocation` in `Core/CobolOO.g4`, an OPERAND alternative
wherever `functionCall` is one (kb/Work PB428). Its parenthesis pair, when written, holds at least one argument
(the §2023:8.4.3.4.2 brace repeats inside the one pair, unlike §2023:8.4.3.2.2's bracketed function arguments), so
`O :: "M" ( )` is refused by the grammar and named COBOL2994 by `CobolErrorStrategy` (kb/Work PB1430).

### 1.3 The context-sensitive word set is triplicated and hand-synced
The set of tokens that are keywords in context but legal user-defined words elsewhere is maintained in
**three** physically separate places that must agree by hand:
- lexer `_dataNameTokens` HashSet — `Core/CobolLexer.g4:30-72` (drives SUBSCRIPT-mode entry);
- parser `cobolWord` rule — `Core/CobolWords.g4#cobolWord`, generated (admits the word in a name slot);
- compiler `ReservedWords` table — `src/WiseOwl.Cobol.Compiler/Validation/ReservedWords.Table.cs` (the §2023:8.9
  reserved-word funnel).
The comment at `CobolLexer.g4:20-21` literally instructs the maintainer to hand-mirror the two grammar
copies ("It MUST mirror the parser's cobolWord rule … When adding a token to cobolWord, add it here"). A
silent desync mis-triggers or fails to trigger SUBSCRIPT mode → a wrong-or-missing parse error with no
diagnostic pointing at the cause. **Note the asymmetry:** `ReservedWords.Table.cs` is ALREADY generated from
`tests/version-matrix/reserved-words.json` by `scripts/gen-reserved-words.ps1` (header at
`ReservedWords.Table.cs:1-6`), and a drift test binds them — so the codegen discipline the other two copies
lack already exists and is proven. The fix is to extend that generator, not invent one.

### 1.4 EditionGateHints re-derives what the `{isXXXX()}?` gate already knew
When an introduction predicate rejects a too-new construct, ANTLR reports a generic `NoViableAlternative`.
`Parsing/EditionGateHints.cs` (207 loc, `Recognize`) then **reverse-engineers** which gated construct was
rejected, via a 29-entry table of `(offending-token, rule-stack, lookahead-window)` signatures
(`EditionGateHints.cs:35-169`). The signatures were "derived empirically" (its own remark) and
are inherently brittle: several arms carry dual-path token-adjacency fallbacks because the rule can pop off
the stack before the error is reported (`:85-88`, `:100-131`). This is a whole subsystem whose only job is
to recover an identity the gate *had at reject time and threw away*. The dossier reproduced a duplicate
diagnostic for an edition-gated construct as a direct consequence.

### 1.5 DialectLevel is double-sourced; edition metadata straddles the assembly seam
`DialectLevel` is stored independently on `CobolParserCoreBase` (`:17`), on `Frontend`
(`Frontend.cs:45`), and on the compiler's `EditionContext`. The canonical `ConstructRegistry` lives in
`WiseOwl.Cobol.Compiler`, which the frontend cannot see (Compiler references Frontend, not vice-versa) — so the
frontend `EditionGateHints` + the preprocessor's reference-format edition gates /
`CopyProcessor` each carry their **own** copy of the edition metadata and the strict/permissive severity
policy. Three independent renders of "removed = error strict / warning permissive."

### 1.6 The binder consumes the tree by string interpretation, not the generated visitor
The `WiseOwl.Cobol.Compiler` binder hand-walks the raw ANTLR context types with **~336 `GetText()` calls** and
string comparisons (dossier; e.g. `DataBinder.cs:155`), rather than the generated typed visitor. ANTLR's
`-visitor` output is generated (`Invoke-Antlr4CSharp.ps1`, its ANTLR step) but only `EditionValidator` uses it. The raw
parse-tree shape is thus a wide, un-narrowed, stringly-typed cross-assembly contract with no façade: any
grammar rule rename ripples into dozens of `GetText()` sites invisibly.

### 1.7 Namespace/assembly coherence (resolved)
Generated code emits into namespace `WiseOwl.Cobol.Frontend.Parsing`, the same root as the assembly `WiseOwl.Cobol.Frontend`
(RootNamespace `WiseOwl.Cobol.Frontend`); the package name is the csproj's `AntlrNamespace` property. The preprocessor, parsing
and diagnostics files declare `WiseOwl.Cobol.Frontend.*` (PHASE 01 renamed the stale legacy-assembly namespaces), and `Frontend.cs`
is self-contained: the preprocessor and parse machinery, `DiagnosticBag` and `TurnEvent` all live in this assembly.

### 1.8 Committed build-output caches and brittle two-stage error handling
`Grammar/.antlr/` and `Grammar/Core/.antlr/` hold ANTLR java-target IDE caches checked into the tree
(`CobolLexer.java`, `CobolPreprocessor.java`, `.interp`, `.tokens`) — build output, and one of them
(`CobolPreprocessor.*`) is a cache of a DEAD grammar. `Frontend.cs:135` catches `catch (Exception)` on the
SLL bail — this masks predicate/lexer-action bugs (a `NullReferenceException` in a semantic predicate) as a
"retry with LL," hiding real defects behind a silent second parse.

### 1.9 Parallel SUBSCRIPT lexer vocabulary — RESOLVED (kb/Work PB2113, §9)
SUBSCRIPT mode re-declared its own `SUB_*` literal/operator/identifier tokens paralleling the DEFAULT-mode tokens,
because the disambiguation of `x(i)`-as-subscript vs `(a+b)`-as-grouping was punted from the grammar into a lexer
mode driven by `PreviousTokenCouldBeDataName()`, and the binder re-parsed the captured token run by hand
(`ReferenceResolver.SplitSubscriptTokens`). §9 removed both: the '(' after a data-name-capable word is now the
virtual token `REF_LPAREN` (its ')' `REF_RPAREN`), the tokens between them are the DEFAULT vocabulary, and the
grammar parses the list (`subscriptPart : REF_LPAREN subscriptList? REF_RPAREN`). One vocabulary, no mini-parser.

The trigger has ONE region exception, and it is a spec rule, not a heuristic (kb/Work PB924): ISO §2023:13.18.54.3
SR9 makes a SUM not preceded by FUNCTION inside a report description entry the report-writer SUM CLAUSE, whose
addend may open with '(' — so the lexer tracks the REPORT SECTION (`TrackReportSection`: opened by its header,
closed by the next section or division header) and a SUM there opens no reference paren
(`IsReportSumClauseKeyword`). SUM is the only §2023:8.9 ∩ §2023:8.11 word that begins a report or data description clause
whose operand can open with '('; `CobolLexerModeDriftTests` pins both regions for all four words.
The exception holds only where a clause can BEGIN (kb/Work PB5652): inside an open parenthesis, or after a token after
which the entry still owes an operand (an arithmetic operator, SOURCE IS, SOURCES ARE, SUM OF, PRESENT WHEN, VARYING's
FROM and BY, a relational word; the lexer's `ReportOperandFollows`), `SUM (` can only be a function-identifier and keeps
the keyword-omitted call's reference paren. The lexer reads no edition for it: at COBOL 2002, which has no SR9,
§2002:12.2.7.3 GR13 makes `SOURCE WA + SUM(WB WC)` the REPOSITORY-declared intrinsic, and from 2014
(§2014:13.18.54.2 SR9) the binder refuses the same tree by name (`IntrinsicBinder.ReportSumClauseWord`, COBOL7933).

The trigger has one POSITION exception besides (kb/Work PB780): a word right after the invocation operator `::` is an
inline method invocation's literal-1 spelled by a constant-name (§2023:8.4.3.4.2; §2023:13.10.3 SR2), never a data-name, so
`OnDefaultLParen` leaves its '(' the plain argument-list `LPAREN`, exactly as after a written literal (`O :: K (X)` lexes
as `O :: "M" (X)` does).

---

## 2. Target architecture — overview

The frontend becomes a **three-layer, single-source-of-truth** stack with a **narrow typed façade** to the
binder:

```
┌─────────────────────────────────────────────────────────────────────────────┐
│  WiseOwl.Cobol.Editions            (NEW lowest assembly — see DESIGN-edition-framework.md)  │
│    ConstructRegistry · ReservedWords · EditionSeverityPolicy · EditionInfo    │
│    (generated from the construct catalogue + reserved-words.json + cobol-words.json)   │
└───────────────▲───────────────────────────────────────────────▲──────────────┘
                │ referenced by                                  │ referenced by
┌───────────────┴───────────────────────────┐   ┌───────────────┴──────────────┐
│  WiseOwl.Cobol.Frontend                        │   │  WiseOwl.Cobol.Compiler          │
│   Preprocessor/   (ns → WiseOwl.Cobol.Frontend) │   │   Binding/ (via façade only) │
│   Grammar/        (2 generated units)      │   │ Validation/VersionConformance│
│   Generated/      (ns → WiseOwl.Cobol.Frontend. │──▶│     Pass (sole edition gate) │
│                    Generated)              │   │   … reads generated ctxs     │
│                                            │   │      + Cst extension members │
│   Parsing/        (ParseSession, recovery) │   └──────────────────────────────┘
│   Cst/            (rule-bearing reads)     │
│   Diagnostics/    (one Diagnostic model)   │
└────────────────────────────────────────────┘
```

Key decisions, each expanded below:

- **D1. ONE superset grammar — no per-edition forks, no edition predicates.** The single grammar recognises
  the union of all editions; every construct parses at every `--std`. Being "four compilers in one" is the
  job of the ONE `VersionConformancePass` over the bound tree, not of the parser — the only surviving
  semantic predicates are the two load-bearing forward-detects (D3). We remove the *duplication and
  reverse-engineering* around edition identity (D3, D4).
- **D2. Generate the context-sensitive word set** (lexer HashSet + parser `cobolWord` rule + the
  `ReservedWords`/gate metadata) from ONE declarative source, extending the existing
  `gen-reserved-words.ps1` codegen. Kill the triple hand-sync.
- **D3. Committed-match construct-id ANNOTATION; edition diagnosis in the `VersionConformancePass`.** Each
  version-gated rule carries a construct-id annotation — a parse *action* plus side-table storage keyed by
  parse context, never a predicate (ANTLR evaluates hoisted predicates speculatively during a failing parse,
  so a gating/stamping predicate mis-attributes constructs). The pass reads the annotation (or a
  self-identifying bound node) and gates via `ConstructRegistry.Check`. No signature table, no
  reverse-signature recogniser — `ReservedWordEditionHints` does not exist in the end state. The two
  load-bearing forward-detects survive: the `openClause` `{is2002() || retryPhraseAhead()}?` and the
  `boolExprAhead()`-based boolean-condition ENTRY (§3.2).
- **D4. Move the canonical edition registry to a shared lowest assembly** (`WiseOwl.Cobol.Editions`) both the
  frontend and compiler reference, deleting the frontend's + preprocessor's metadata/severity copies. (Owned
  by DESIGN-edition-framework.md; this doc specifies the frontend's *consumption*.)
- **D5. Delete the 5 dead grammars; split the JSON/XML fragment** — move the live
  `inlineMethodInvocationStatement` into `Core/CobolOO.g4`, delete the non-ISO JSON/XML rules and their
  dispatch arms, delete the now-empty fragment.
- **D6. Put the rule-bearing reads in `Cst/`** as EXTENSION MEMBERS on the generated contexts (amended, kb/Work
  PB2731). The binder and the validation passes read the generated contexts through `frontend.parse`, the boundary
  DESIGN-architecture-review §8.1 approves; what crosses into `compiler.model` and `compiler.bound` is decided there
  (kb/Work PB2398: no parse context past binding). The wrapper-struct façade this decision first named, with its
  implicit conversions and its `Context` escape hatch, is deleted: two sanctioned ways to read one clause was one
  too many.
- **D7. One `Diagnostic` type end-to-end**, one `ParseSession` orchestrator, narrowed exception handling,
  fail-hard portable regen unchanged in behavior but with the package name in an MSBuild property.
- **D8. Bring the generated-namespace rename forward** to `WiseOwl.Cobol.Frontend.Parsing` (it is free and
  removes the `using Core =` alias everywhere), and fix the stale `Frontend.cs` banner + preprocessor
  namespaces in the same wave.

---

## 3. Target design — detail

### 3.1 Grammar fragment factoring (unchanged shape, corrected membership)

The two generated units stay: `Grammar/Core/CobolLexer.g4` (lexer) and `Grammar/CobolParserCore.g4`
(parser). The parser grammar is the compilation-group skeleton ("A structured compilation group consists of zero, one, or
more compilation units", §2023:10.1: `compilationUnit`, `compilationGroup`, `programUnit`, `nestedProgram`,
`endProgramHeader`) and the import list, and nothing else; every other rule lives
in the fragment of the clause or statement whose general format defines it (DESIGN-architecture-review §8.4, the
regroup of kb/Work PB2410), and no rule name is defined in two files (`GrammarRuleUniquenessDriftTests`):

```
import CobolIdentification, CobolEnvironment, CobolData, CobolProcedure, CobolExpressions, CobolReportWriter, CobolIO,
       CobolControlFlow, CobolOO, CobolScreen, CobolDeclined, CobolCommunication, CobolWords;
```

`CobolExtensionsJsonXml` is **removed from the import list** (D5). Each fragment states what it owns in a banner
at its top:

| Fragment | Owns | Version-gated content (construct-id annotated; gated by the pass) |
|---|---|---|
| `CobolIdentification.g4` | the identification division ("The identification division identifies the program", §2023:11.1): its header, PROGRAM-ID/FUNCTION-ID, the OPTIONS paragraph, the obsolete comment-entry paragraphs | the header-optional unit (2002), OPTIONS (2002) |
| `CobolEnvironment.g4` | the environment division: its header, the configuration section (SOURCE-COMPUTER, OBJECT-COMPUTER, REPOSITORY) and SPECIAL-NAMES with ALPHABET/CLASS/CURRENCY ("the SPECIAL-NAMES paragraph, which provides a means for specifying the currency sign", §2023:12.3.1) | REPOSITORY (2002), FOR NATIONAL (2002) |
| `CobolProcedure.g4` | the procedure division ("contains statements that are to be executed", §2023:14.1): its header, declaratives, sections, paragraphs, sentences, the statement dispatcher, the shared arithmetic rules, the nucleus statements (ADD … COMPUTE, MOVE, CALL, ENTRY, ENTER, CANCEL, SET, ALLOCATE, FREE, ACCEPT, DISPLAY, GOBACK, RAISE, RESUME) | RAISE/RESUME/RAISING (2002) |
| `CobolExpressions.g4` | arithmetic/condition/boolean tiers, FUNCTION calls, literals, the identifiers ("Additional forms of reference are identifiers and condition-names", §2023:8.4.1: data reference, qualification, subscripts, reference modification, address-identifiers, receiving forms, object references) | boolean operator tiers (2002), XOR (2023) |
| `CobolData.g4` | level entries, PIC, USAGE (incl. the shared `encodingPhrase`/`endiannessPhrase` the OPTIONS clauses also cite), OCCURS(+DYNAMIC), REDEFINES, VALUE, TYPEDEF/TYPE | OCCURS DYNAMIC (2014), TYPEDEF/TYPE/BASED/PROPERTY (2002), the USAGE float format phrases (2014) |
| `CobolIO.g4` | FILE-CONTROL/SELECT, OPEN/READ/…, SORT/MERGE, sharing/lock | SHARING/LOCK/RETRY/UNLOCK (2002) |
| `CobolControlFlow.g4` | IF/EVALUATE/PERFORM/GO TO/SEARCH/ALTER/USE/EXIT/STOP/CONTINUE | PERFORM LOCATION (2023) |
| `CobolOO.g4` | CLASS/INTERFACE/METHOD, INVOKE, **inline method invocation** (`::`, §2023:8.4.3.4) | all (2002) |
| `CobolReportWriter.g4` | RD, report groups | — |
| `CobolScreen.g4` | SCREEN SECTION (parse-only today) | — |

**Rationale for keeping the fragment split:** ANTLR import fragments give physical cohesion per subsystem
with zero runtime cost. Version-gated rules live *inside* their subsystem fragment, each carrying its
committed-match construct-id annotation (introduction editions single-sourced in `constructs/`, decided
by the `VersionConformancePass`); fragment-at-a-time landing keeps the incremental discipline of
`feedback_grammar_version_factoring`. Forking grammars per edition would 4× the maintenance for a model the
superset grammar + one pass already express correctly.

### 3.2 Edition-gating strategy — superset parse + committed-match construct-id annotation

**Principle:** the grammar recognises the union of all editions and never decides edition legality. A
parse-time reject would force the parser to re-derive the construct's identity after the fact (the
`EditionGateHints`/`ReservedWordEditionHints` reverse-signature trap, §1.4) — and a *predicate* cannot carry
the identity either, because ANTLR evaluates hoisted predicates speculatively at the stuck token during
failing/exploratory parses, so a gating or stamping predicate fires on paths that never match and
mis-attributes the construct. The design therefore uses a **committed-match construct-id ANNOTATION**: a
parse *action* that runs only when its alternative has actually matched, storing the `ConstructId` in a
side table keyed by the parse context:

```csharp
// CobolParserCoreBase (target)
private readonly Dictionary<ParserRuleContext, ConstructId> _constructIds = new();
/// Committed-match annotation: invoked from a rule ACTION after the alternative matched.
protected void Construct(ConstructId c) => _constructIds[Context] = c;
public IReadOnlyDictionary<ParserRuleContext, ConstructId> ConstructIds => _constructIds;
```

Grammar sites carry the annotation, not a gate — every alternative parses at every `--std`:

```
    | occursDynamicClause {Construct(ConstructId.OccursDynamic);}   // parses at EVERY --std
    | allocateStatement   {Construct(ConstructId.Allocate);}
```

Edition legality is decided in exactly ONE place: the `VersionConformancePass` over the bound tree
(`docs/rearchitecture/DESIGN-version-conformance-pipeline.md`). Bound nodes carry a `.Syntax`
back-reference; the pass reads the construct id (from the side table, or from a self-identifying bound
node), asks `ConstructRegistry.Check` (single-sourced from `constructs/`), and emits the
COBOL0900-band diagnostic through `EditionSeverityPolicy`. Because the identity is never thrown away,
there is no reverse-signature recogniser: `ReservedWordEditionHints` does not exist in the end state, and a
new gated construct is self-registering (add the `constructs/` row + the annotation; no empirical
signature step).

**The two load-bearing forward-detects.** Exactly two semantic predicates survive in the grammar, and both
are *disambiguation* devices (choosing between two parses that are each legal somewhere), not edition gates:

1. **`openClause` — `{is2002() || retryPhraseAhead()}?`.** `retryPhraseAhead()` is true iff, with `RETRY` at
   the lookahead in the OPEN-clause position, the following tokens form a complete retry tail
   (arithmetic-expression `TIMES` | `FOR?` arithmetic-expression `SECONDS` | `FOREVER`) AND at least one
   further candidate file-name token remains before the sentence terminator (`openFileSpec+` must stay
   satisfiable). Consequences: `OPEN INPUT RETRY FOREVER.` (no trailing name) stays a two-file-name list at
   85; `OPEN INPUT RETRY 5 TIMES F.` forward-detects (an integer can never be a file name); the genuinely
   ambiguous `OPEN INPUT RETRY FOREVER F.` resolves to file names below 2002 (`RETRY` is a legal §2023:8.9 user
   word there) and to the phrase at ≥2002 (`is2002()` is true; the §2023:8.9 funnel reserves RETRY). Fail-safe: a
   missed real gate degrades to a neutral parse error, never a wrong edition claim.
2. **The boolean-condition ENTRY — `boolExprAhead()`** (`CobolParserCoreBase.cs:69`), generalized to fire at
   all editions using operand-adjacency (the highest-scrutiny site: it shares the comparison DFA).
   Legality of the boolean operators themselves is decided by the pass
   (`Check(BooleanOperators2002)`).

No other `is85()/is2002()/is2014()/is2023()` predicate survives in the grammar.

### 3.3 Lexer & token organization — one word source, shared literal fragments

**3.3a Single source for context-sensitive words (D2).** A new declarative source
`tests/version-matrix/cobol-words.json` (sibling of the existing `reserved-words.json`) lists every
context-sensitive word with the facts all three consumers need:

```json
{ "word": "LENGTH", "token": "LENGTH", "userWordAt": [85,2002,2014,2023],
  "reservedFunnelAt": [], "note": "FUNCTION LENGTH / START WITH LENGTH" }
```

`scripts/gen-cobol-words.ps1` (extends the proven `gen-reserved-words.ps1` pattern) generates THREE outputs
from it:
1. `Parsing/CobolLexerWordSet.g.cs` — a committed generated DATA class, `CobolLexerWordSet` (NOT under
   `Generated/`, so `dotnet clean` keeps it), carrying the subscript-trigger set (`DataNameTokens`), the
   reservation-gated set (`IsReservationGated`) and the keyword-where-free words (`IsKeywordWhereFree`); it names the
   generated lexer's token-type `int` constants through a `using static`, and the lexer's hand-written superclass
   (`Parsing/CobolLexerBase.cs`, kb/Work PB2726) and the parser read it.
2. `Grammar/Core/CobolWords.g4` — a generated parser fragment holding TWO rules, `cobolWord` and
   `reservedGatedWord`, imported by `CobolParserCore.g4`.
3. It cross-checks against `reserved-words.json` (RW-1: a subscript-trigger-only word must be 2023-reserved,
   with exact reconciliation pins on both asymmetry sides) so the two sources cannot silently disagree; a
   violation fails generation (fail-hard, like the existing drift test).

**The reservation gate is TOKEN-LEVEL, and the gate set itself is DERIVED — there is no flag (kb/Work PB693,
PB655).** ISO §2023:8.3.2.1 SR1 is the whole rule: *"Reserved words shall not be used as user-defined words or
system-names."* A lexer token that §2023:8.9 reserves at SOME editions is a keyword there and an ordinary user-defined
word at the others (GOBACK and NULL at COBOL-85, ALTER and AUTHOR from 2002, CONSTANT at 85, …). Step 4b of
`gen-cobol-words.ps1` computes that set from `reserved-words.json`: a `nameSlot` row whose word is reserved at
>=1 edition is gated, full stop. A gated word is **never a `cobolWord` alternative**; its only grammar home is
the generated `reservedGatedWord` rule — an alternative of every DEFINITION slot (`dataName`, `programName`, the
SELECT file-name) and of `procedureName`, the one rule of every procedure-name slot, definitions (`sectionName`,
`paragraphName`) and REFERENCES (PERFORM, GO TO, ALTER, RESUME AT, the SORT / MERGE procedures) alike — with no
predicate and one action, `gatedDeclaration`. The procedure-name references are the one reference slot that has it
(kb/Work PB4206) because they are the slot a statement reading competes for: RECEIVE, SEND and VALIDATE begin
statements, so without the arm `PERFORM RECEIVE.` parsed as an inline PERFORM whose RECEIVE statement refused the
period and `GO TO SEND.` as the 1985 target-less GO TO followed by a SEND statement, a COBOL0001 at the period that
never named the word. The full-context prediction still prefers every reading that parses (the inline PERFORM is the
earlier alternative), and the only procedure-name lists — GO TO … DEPENDING's, ALTER's entries — end at a keyword
(DEPENDING, TO) no statement's verb can supply, so neither list can absorb the next statement's leading verb, the
risk PB693 kept the arm off the reference slots for. A data or file REFERENCE keeps no arm: its error falls AT the
word and is re-coded (below).

A word reserved at EVERY edition (READ, DISPLAY, MOVE, EXIT) is no gated word: it is a keyword token with no name-slot
arm, and it cannot have one, because a keyword alternative in `procedureName` would compete with every statement and
header reading it is one of (`EXIT.` is a statement and would be a header). So the procedure-name slot answers for it
after the fact, and only on a syntax error (kb/Work PB4229): `CobolParserCoreBase.ReservedProcedureName` takes the
offending token and the first token of each open rule and of the rule each matched last (the misread statement begins
at the word), keeps those §2023:8.9 reserves at the edition, and re-reads the sentence from its first token through its
separator period with that one word retyped to `IDENTIFIER` (`Reading`, the speculative `ParserInterpreter` parse
`ReadingParses` uses too), as a `sentence` and, when the word begins it, as a `sectionDefinition` and a `paragraphDefinition`
(the two headers; kb/Work PB4230 deleted their former union rule). A complete reading with the
word under `procedureName` is what the source means, and `CobolErrorStrategy.Report` names the word with COBOL0901 at
the word, covering the sentence through its period as the one fault and discarding the misreading's tail as orphaned:
`PERFORM READ.`, `PERFORM READ THRU P1.`, `GO TO READ.`, `GO TO P1 READ DEPENDING ON N.`, `ALTER READ TO P1.`,
`DISPLAY SECTION.` — each one diagnostic. A genuine fault elsewhere fails every re-read (`PERFORM DISPLAY X.`
without END-PERFORM, `MOVE X TO` before a DISPLAY), and its own report stands. **A VERB AND ITS PERIOD ALONE (`STOP.`,
`DISPLAY.`, `READ.`, `FREE.`, `VALIDATE.`) IS A HEADER ONLY WHERE THE PROGRAM NAMES THE WORD AS A PROCEDURE (kb/Work PB4283, both
arms, one decision: `CobolParserCoreBase.IsBareVerbSentence` and `NamedAsAProcedureElsewhere`; branch review R1-1 had decided the
always-reserved arm without it).** The same text is an incomplete statement and a paragraph header (§2023:14.4.3), and the only
evidence the source USES the word as a user-defined word (§2023:8.3.2.1 SR1) is a procedure reference to it elsewhere: every other
token of the word's type is re-read in its own sentence with the word retyped `IDENTIFIER`, and a reading that puts it under
`procedureName` is a reference (`FREE ptr.`, a statement of the same verb, is not). With a reference the sentence is the
header, the word is named ONCE with COBOL0901 at the first use in source order (the bound-tree funnel's rule for a gated word,
`CobolErrorStrategy._procedureWordsNamed` for a verb reserved everywhere), and the header draws nothing of its own; with none
it is the verb's incomplete statement and keeps the statement's own report: COBOL0001 at the PERIOD, the token where the operand
the verb's general format prints is due, for every such verb (kb/Work PB4494), inside a paragraph and where a header could
stand alike. A gated verb is the one the prediction does not carry to its period: the paragraph-header reading stays alive
beside the statement's, the statement dies at the period, and the header, refused by the predicate, is the sole survivor, so
ANTLR's failure stands at the verb in the paragraph's own rule, whose recovery would discard every sentence after it. The
error strategy decides that sentence itself, ahead of the prediction, in `CobolErrorStrategy.Sync` (`SkipsBareVerbSentences`):
it reports at the period (`FaultOfABareVerb` does the same for a failure that still reaches `ReportNoViableAlternative`) and
consumes the verb and its period, a run of them one after another, so the sentences after it keep their own reports. The one
decisions, both in `CobolParserCoreBase`: `SentenceIsTheVerbsStatement` (a bare verb that no procedure reference names: the
sentence is the verb's statement) and `IsIncompleteVerbSentence` (that, and the verb alone is no statement: `FREE.`, `DISPLAY.`,
but not `GOBACK.`, `COMMIT.`, `ROLLBACK.`, complete with no operand and never faulted or consumed; the grammar answers with one
parse of `statement` per verb type, `VerbAloneIsAStatement`). The recovery and the report ask the second; the readings below ask
the first. For a gated word the first is the grammar's own predicate
(`procedureHeaderHere`: a bare statement verb is not a header without the evidence; a word no statement begins with, `END-DISPLAY`, is
unchanged) and the error strategy's (`ReservedWordUse` returns no violation); for a verb reserved everywhere it is
`ReservedProcedureName`'s choice of readings. A word no statement begins with, written as a paragraph header after the
division's last sentence (`ZERO.`, `FILLER.`, `TALLYING.`), ends the division's paragraph list before the error is read,
so "in the procedure division" is also read from the division the parse completed last (`EndsWithAProcedureDivision`,
kb/Work PB4284), and the word draws COBOL0901 as every other reserved header does. A reserved word in a DATA reference slot
(`MOVE READ TO X`) is not this rule's: its error falls at the word and is still the strategy's own report.

The user-word reading is decided on the TOKEN, before the parse that counts (`Parsing/ReservationGateRewriter`;
its `ParseToFixpoint` is THE gate loop, and EVERY whole-group parse calls it — the group's own parse
(`Frontend.LexAndParse`), its copies (`Frontend.ParseCopyOf`) and a recorded skeleton's re-parse
(`FragmentParse.ParseUnit`) alike, because a front end that skips the loop can never read a gated word as a name; train 49
dropped PB655 over exactly such an arm). Every round of the loop is the ONE whole-group pass, `CobolTokenStream.ParsePass`
(kb/Work PB6253): which words a round frees depends on the offenders its error recovery reports, and when the skeleton's
re-parse wrote its own pass under ANTLR's default strategy it could read the defining group's text another way.
`ReservationGateParseEntryDriftTests` fails on any source file but `CobolTokenStream.cs` that calls `compilationUnit()`
and on any caller of the pass but the loop; `GroupParseAgreementDriftTests` parses one group both ways. A parse pass that meets a gated word the compile edition leaves free
(`userWordHere`) either in a `reservedGatedWord` user-word slot (or the computer-name system-name slot, which offers it only where the word is free, kb/Work PB5804), or as the offending token of a syntax error
(the keyword reading failed, and the only other reading §2023:8.9 leaves is a user-defined word — this is how a name
introduced in a slot that does not offer `reservedGatedWord`, an index-name or a SPECIAL-NAMES class-name,
is reached), has found a user-defined word: every occurrence of that word is retyped to `IDENTIFIER` and the
source is parsed again. Each round frees at least one more word and a retyped token can never be declared again,
so the loop ends; a program that declares no such word parses exactly once, and only the last pass's diagnostics
are reported. Where §2023:8.9 RESERVES the word nothing is retyped: a declaration or a procedure-name matches
`reservedGatedWord` and `VersionConformancePass`'s funnel answers with the targeted COBOL0901 (`VisitReservedGatedWord`,
which hangs on the RULE — a new user-defined-word slot needs no C#), and any other reference fails to parse and its
syntax error is reported as COBOL0901 by `CobolErrorStrategy.ReservedWordUse` (below). **The word class is the gated words AND the
verbs (kb/Work PB4208).** A word `statement` can begin with (`ParserGrammarFacts.StatementOpeners`, read off the ATN) that §2023:8.9
reserves at this edition is the same misuse written as an operand whether or not the edition gates it: `MOVE CONTINUE TO W-X.`
drew COBOL0001 and a COBOL2269 at TO (CONTINUE parses as a statement of its own, so the recovery resumed at it), `MOVE EVALUATE
TO W-X.` three. Only a gated word or a verb is named so: a reserved word that begins no statement (`MOVE TO W-X.` misses its
sender) keeps the strategy's own diagnosis. **The decision is ONE for the report and for every recovery of the word:** a verb
that correctly begins the NEXT statement after an incomplete one (`MOVE W-X TO` then `RECEIVE FROM W-X GIVING W-Y W-N`) is not a
misused name, the fault is the missing receiver (kb/Work PB4207), so `ReservedWordUse` also asks the grammar, never a list, whether
the statement the word would begin is a complete reading (`CobolParserCoreBase.ReadStatementAt`, a speculative
`ParserInterpreter` parse of `statement` from the OFFENDING token up to the separator period, which a failed prediction has not
reached — the one helper, `ReadingParses`, that also answers `entryNameHere`'s clause reading; a reading is COMPLETE when it parses and
ends at the period or at a token of the rule's context-free `ParserGrammarFacts.FollowSet`, read off the generated ATN, and `ReadingParsesFollowDriftTests`
pins the two facts of the grammar that carry it: TO, '=', GIVING and FROM never follow a statement, the next verb and the scope
terminators do). Where it parses the report is the
ordinary one and the recovery resumes at the verb, the statement read as written; where it does not (`GOBACK` in `MOVE GOBACK TO
W-X`, a prefix that stops at a token no statement is followed by AND that the sentence itself needs: it reads whole with the statement's
tokens taken as ONE operand, `MOVE X TO W-Y.`, `ADD X TO W-N.`) the word is the operand. A statement that stops before it is whole
(`StatementReading.Faulted`: the verb and one token or more, then the period or a token a statement may be followed by, the next
statement's verb, a scope terminator or a phrase of the enclosing statement: `MOVE W-X TO` then `ADD 1 TO.` or `ADD 1 TO DISPLAY W-Y.`,
`DISPLAY W-Y UPON.`, `ADD 1 TO END-IF`, a statement with an operand missing of its own, reviews R1-1 and R2-1; or a token no statement is followed by that
no reading of the sentence has a place for, `ADD 1 FROM W-Y.`: `ADD 1` parses, FROM follows no statement and `MOVE W-X TO X FROM W-Y.` is refused,
so the FROM is the ADD's own stray word, kb/Work PB4285 item 3 — `CobolParserCoreBase.SentenceReadsWithOneOperandFor`) is also the next statement, unless the word read as a user-defined
word goes at least as far (`OffendingPosition.NameReach`, the tokens from the word on that the parse takes with an `IDENTIFIER` at it,
against the tokens the statement reading took before it stopped): of two readings of the tokens, the one that goes further is the
one the report names (review R3-1), and on a tie the name reading is the one §2023:8.3.2.1 SR1 forbids. So `DISPLAY RECEIVE W-X.` and `MOVE
W-X TO MOVE W-Y.` are names (the name carries the sentence), `MOVE W-X TO RECEIVE W-Y` then `DISPLAY W-Z UPON.` too (the RECEIVE
statement stops at the DISPLAY after two tokens, the name reading carries on to the fault in the sentence: COBOL0901, then that
fault), while `MOVE W-X TO` then `ADD 1 TO.` is a statement (the name reading stops at the 1). **Three recoveries read that
decision.** The resynchronization after the report (`ConsumeUntil`, `IsReportedReservedOperand`) consumes the word as the
operand it stood for, before resynchronizing, because a verb is in every statement-level recovery set and the base recovery resumed
AT it, parsed it as its statement and refused the next token — `DISPLAY RECEIVE.` drew COBOL0901 and a second `unexpected '.'`
(kb/Work PB3248; one occurrence, one §2023:8.3.2.1 SR1 violation, one diagnostic). The single-token deletion asks the same question
(`IsReservedOperand`): it decides before its report is made, so it asks `ReservedWordUse` of the token's own position, which reads only
the position (hint 13's test is `UnownedScopeTerminator`, shared, not read off the hints; and a word where a closed format's
clause list stands, `ClosedFormatResidue`, is that format's own refusal, hint 0g, never a misused name: `PROPERTY WITH NO GET SET.`
keeps its COBOL1941). A word the report will call a misplaced
keyword (a stray scope terminator, a phrase word where no user-defined word can stand, kb/Work PB4132, the next statement's verb) is
therefore never deleted as a refused name. The deletion declines to delete a token that may follow the missing element (kb/Work
PB4133, §3.11), and a reserved verb may follow a missing condition, as an inline PERFORM's first statement. So `PERFORM UNTIL
RECEIVE W-X = 1 DISPLAY "X" END-PERFORM` kept the word and lost the PERFORM's reading, which drew a false COBOL5506 "expected
TIMES" at DISPLAY. The decline therefore yields where the word is the operand: the deletion drops it, W-X stands in the condition,
and the fault is the one COBOL0901. **Where deletion cannot repair it the word is read as the name (kb/Work PB4218, single-token
SUBSTITUTION, ANTLR's missing third repair).** When the word is the WHOLE operand (`PERFORM UNTIL RECEIVE = 1 DISPLAY "X"
END-PERFORM`) nothing remains of the condition once it is dropped, the resynchronization stopped at the `1` (an integer begins a
TIMES phrase), the PERFORM lost its UNTIL reading and the same false COBOL5506 followed. So after the report the word is retyped
`IDENTIFIER` in the stream (`CobolParserCoreBase.ReadAsUserWord`, undone by the parser's `Reset` so no pass reads another's repair)
and the parse goes on with the name the user wrote: in `SingleTokenDeletion` (the mismatch and the loop `Sync`, where the parse
expects an `IDENTIFIER`), and in `Report` for a failed PREDICTION that died at the word ahead of the parser (`PERFORM VARYING RECEIVE
FROM 1 …`: the recovery resumes at the decision's first token and re-parses the construct). Both only where the name lets the source
go on (`OffendingPosition.NameLetsTheSourceContinue`: a walk that takes an `IDENTIFIER` at the word then the token after it);
otherwise (`MOVE W-X TO` then `SEND TO W-X.`) the word is consumed as above.

The same loop settles the one other token decision only the parse can make — is this figurative ZERO an arithmetic
operand? (kb/Work PB3981, PB4120). A BARE figurative ZERO in a slot the grammar types arithmetic-expression alone
(`SET IX UP BY ZERO`, `CONTINUE AFTER ZERO SECONDS`, `ALLOCATE ZERO CHARACTERS`; §2023:8.8.1.1 admits "the figurative
constant ZERO (ZEROS, ZEROES)") has no neighbour that shows the expression, so the rewriter leaves it figurative and the
slot refuses it: a pass that fails AT a figurative ZERO puts it on trial as `ZERO_ARITH` and parses again, and a trial
refused at the ZERO again goes back (`MOVE X TO ZERO`). No slot list exists: the failing parse is the grammar's answer,
so the next arithmetic-expression-only slot is covered. And a figurative ZERO
followed by a sign touching its literal (`ZERO -1`) is read as an operand-list item before the parse
(`ZeroTokenRewriter.IsSignOfNextLiteral`, kb/Work PB3962), which is wrong where the grammar puts an arithmetic
expression (`COMPUTE X = ZERO -1`, `IF X = ZERO -1`): there the characters are a subtraction written without its
second space, and §2023:8.7.1 refuses it by name (COBOL2993) as it refuses `Y -1`. A pass that fails AT such a sign
(`ZeroSignReading.Revise`, fed by the same offender witness as the gate's second witness) makes that ZERO
`ZERO_ARITH` and the source is parsed again; if the arithmetic reading fails at the ZERO or its sign too
(`MOVE ZERO -1 TO X`) the ZERO goes back to figurative and is never tried again, so a source wrong either way
reports the operand-list reading's error at the sign. The decision is the grammar's position, asked of the grammar,
and the next front end that calls `ParseToFixpoint` inherits it.

⛔ **WHY NOT A PREDICATE — it was one, and it could not work (kb/Work PB655, `feedback_left_edge_predicates`).**
Until PB655 every gated word was a `cobolWord` alternative behind `{userWordHere("W")}?`. ANTLR evaluates a
semantic predicate only at the LEFT EDGE of the decision it is predicting, and `cobolWord` sits deep inside every
reference, so for every ENCLOSING decision the gate was invisible: at COBOL-2002, where NULL is reserved,
`SET P TO NULL` chose the SET-to-identifier format on the strength of a NULL "name" the gate then refused, and the
parse failed with COBOL0901. Admitting PB655's 73 words that way turned 115 Conformance cases red. A token
type is visible to every prediction; that is the whole reason the gate lives there.

⛔ **WHY DECLARED, NOT MERELY FREE — a DETERMINATION.** The union grammar still spells a construct at the editions
that lack it so its named edition gate can answer (`GOBACK.` at COBOL-85 → "the GOBACK statement requires
COBOL-2002"), and the migration mode admits a word the edition ADDED while that word is also the edition's
keyword. Retyping every free word unconditionally (GnuCOBOL's per-standard reserved list) would turn `GOBACK.` on
its own line at COBOL-85 into a PARAGRAPH named GOBACK — silently. So a free word is a user word exactly when the
program uses it as one. A keyword alternative whose word is free at the compile edition and that the program did
not declare is an undeclared user-word reference where §2023:8.9 gives it no keyword reading: `classConditionName`'s BOOLEAN
and the seven 2014 numeric-content words are read as class-name-1 by `ConditionBinder` there (→ COBOL1639),
which the ORDER of the `classConditionName` alternatives used to do while the gate was a predicate.

**The same decision reaches every re-parse of the text (`Parsing/TokenRetypes`).** The binder RE-LEXES source
text for the D18 subscript / reference-modifier segment and the D2 keyword-omitted argument list
(`FragmentParse`); a fragment that lexed afresh would read `T(GOBACK + 1)` — GOBACK a declared item at COBOL-85 —
as the keyword again. `TokenRetypes` (the `>>COBOL-WORDS` map plus the freed words) is stored on the tree
(`CompilationUnitContext.TokenRetypes`), carried by `BindSession` → `DataBinder` → `BinderContext`, and applied by
`FragmentParse` exactly as `LexAndParse` applies it — which also gives the fragments the `>>COBOL-WORDS` retype
they lacked.

⛔ **A GATED WORD A FORMAT STILL SPELLS AS A KEYWORD, WHILE §2023:8.9 LEAVES IT FREE, READS ITS KEYWORD POSITION THROUGH A
GENERATED RULE THAT ACCEPTS THE RETYPED SPELLING (kb/Work PB2623, PB3794).** The retype is by WORD, so a program that
declares the word also turns the keyword occurrences of that word into `IDENTIFIER`, and a format position that spells
only the token never sees its keyword: `01 MESSAGE PIC 9.` then `RECEIVE … CONTINUE AFTER MESSAGE RECEIVED` at 2023 was
refused at RECEIVED. The words this happens to carry the DETERMINATION in their `cobol-words.json` row,
`keywordWhereFree` (the format and edition, cited), and `gen-cobol-words.ps1` step 5c emits one rule per row into
`CobolWords.g4`, `<word>Keyword : TOKEN | {wordAhead("WORD")}? IDENTIFIER` (the one word-text predicate, so a
`>>COBOL-WORDS` synonym steers it too); the hand grammar spells such a word ONLY through its rule. The three:
METHOD (the END METHOD marker, §2023:10.6.1 / §2023:10.7.2, and EXIT METHOD, removed at 2023 by Annex E.2 item 1 and read under
`--permissive`; the printed 2023 §2023:8.9 list names METHOD-ID, not METHOD, PDF printed page 206); MESSAGE (the 2023
RECEIVE statement's CONTINUE phrase, §2023:14.9.31.2; 2023 §2023:8.9 lists MESSAGE-TAG only); MULTIPLE (the LOCK MODE clause's
LOCK ON phrase, §2023:12.4.5.9.2, a 2002 introduction, where §2023:8.9 reserves the word at 85 only and §2023:8.10 lists it as that
phrase's context-sensitive word). ORDER (the SORT statement's `[WITH DUPLICATES IN ORDER]`, §2023:14.9.40.2, and the ORDER TABLE
clause) carries NO determination: it is reserved at EVERY edition (kb/Work PB3957), so the gate never retypes it and the
hand grammar spells the bare `ORDER` token; the one way to free it, `>>COBOL-WORDS UNDEFINE`, withdraws the syntax that
requires it (§2023:7.3.10.4 GR3), and `gen-cobol-words.ps1` step 5c refuses a `keywordWhereFree` row on a word reserved at
every edition. `CobolWordsDriftTests` holds all of it: the
generated rules are exactly the rows, of the one shape, on gated words; no hand-written rule spells a row's bare token;
and the determinations are RE-DERIVED from the standard where the standard is in the repository: every gated word
2023 §2023:8.9 leaves free that a 2023 general format underlines (`<u>WORD</u>` in `specs/ISO_COBOL_2023.md`), and every gated
§2023:8.10 word, must carry one, so the next such word fails a test instead of a user's program. A word dropped by 2023
§2023:8.9 that no 2023 format spells (CLOCK-UNITS, EVERY, POSITION, PROCEDURES, PROCEED, REFERENCES: their constructs are
1985-only) needs no rule; the earlier editions' texts are not in the repository, so a determination for them would
stand on its row's citation.

⛔ **WHERE A DECLARED FREE WORD'S USER-WORD READING FAILS, ITS KEYWORD IS PUT BACK, SO A LATER CONSTRUCT'S EDITION REFUSAL
STAYS REACHABLE (kb/Work PB4933, PB4958).** The union grammar spells a construct at the editions that lack it so its named
refusal can answer, and a gated word that heads or begins such a construct is free exactly there. Retyped with the rest,
`01 SCREEN LINE 1.` in a COBOL-85 SCREEN SECTION made the header COBOL0001 "unexpected 'SCREEN'" instead of COBOL1560;
`01 TYPEDEF PIC X.` made `01 T PIC X TYPEDEF.` at 85 COBOL1941 "'TYPEDEF' is not a clause" instead of the clause's COBOL0900;
a FACTORY paragraph header drew COBOL5506; and every clause and paragraph a closed format's list opens with a gated word
(the USAGE words, BASED, ALIGNED, GROUP-USAGE, PROPERTY, CONSTANT RECORD, the FD's FORMAT and LABEL, SHARING, PADDING,
RERUN, the REPOSITORY and OPTIONS paragraphs, the five comment paragraphs from 2002, COMMUNICATION and CD at 2014 and 2023)
lost its edition refusal the same way. `ReservationGateRewriter.ParseToFixpoint` therefore runs a third round. Before a
word's retype, `KeywordsReadIn` records the source offset of every token of it the pass's tree holds outside
`reservedGatedWord`, in a rule that spells the token, that was no syntax error's offending token: the occurrences whose
keyword reading the gate has SEEN parse. A later pass whose user-word reading of such a token fails, a syntax error at it
or a closed format's error production (`ClosedFormats.IsErrorProduction`) that holds it (`NameReadingsRefused`), gives it
its keyword type back (`TokenRetypes.KeptKeywords`, by source offset, so a re-lex of the same text keeps it and a
fragment, a slice of it, applies none: `TokenRetypes.RewriteSlice`; a token retyped earlier in the same stream remembers
its keyword type, `RetypedToken`), and the source is parsed again. §2023:8.3.2.1 leaves such a word two readings, the
user-defined word and its keyword; the parse decides between them per OCCURRENCE. A word freed only by the second witness
loses nothing it should keep: its offending token is no keyword reading (`01 LOCAL-STORAGE SECTION.` at 85 stays an entry
named LOCAL-STORAGE).
**Why per occurrence, not a per-word determination.** PB4933 first gave the header words a row determination,
`refusalWhereFree`, that kept every keyword token of the word on the claim that no reading of the free word competes at
any of its keyword positions. The claim fails for every clause a data description entry can hold: `ASCENDING KEY IS K
TYPEDEF` at COBOL-85 keys the table on the item TYPEDEF, and the clause reading of TYPEDEF parses there too, so a TYPEDEF
row made that legal COBOL-85 program a COBOL0900 (measured on PB4958's build). The per-word rule also needed an exemption
list for the source-unit words (FACTORY, CLASS-ID, ...); the per-occurrence rule needs none: where the user-word reading
parses (`GOBACK.` as a paragraph header, `FUNCTION-ID. X.` as two COBOL-85 paragraphs, the KEY list), the word stays a
name. The determination, its generator step and its drift tests are deleted.
**Why not a keyword rule.** The `<word>Keyword` rule above was tried first for the headers and fails there: its
IDENTIFIER arm at a header is in every predicate-blind reading of the ATN the error strategy makes, so recovery sets, the
missing-period walk and the closed-format residue read EVERY user-defined word there as the header (`MAIN SECTION.` after
a missing period became a missing period before the LOCAL-STORAGE SECTION, `WIBBLE GLOBAL.` in the identification division
named GLOBAL instead of WIBBLE). Putting the token back changes no grammar rule, so the parse of a program that declares
the word reads the construct exactly as one that does not. `DeclaredFreeWordKeywordTests` computes, from the generated
parser's ATN, every gated word that opens an alternative of a closed format's list and that §2023:8.9 leaves free at some
edition, requires a sample of each, and compiles each sample with and without an item of that name: the two must draw the
same diagnostics, so the next such word fails a test.

⛔ **NO LEXER TOKEN MAY COST THE USER A WORD ISO LEAVES FREE (kb/Work PB655).** A word the lexer tokenizes never
reaches `IDENTIFIER` by itself, so without a `nameSlot` row it is refused as a user-defined word at every edition.
`CobolWordsDriftTests.LexerWordTokens_Cost_The_User_No_Word_Iso_Leaves_Free` joins the COMPILED lexer vocabulary
against the rows: every single-word token must be admitted (a §2023:8.10 context-sensitive word as a plain `cobolWord`,
a §2023:8.9-straddling word through the token-level gate), be §2023:8.9-reserved at all four editions, or be one of the
`extensionReserved` words ISO §2023:4.2.10 lets an implementation reserve for a nonstandard extension (documented as
`docs/CONFORMANCE.md` D-RW1).

**`userWordHere` is the §2023:8.9 admission rule, and it lives in `ReservedWordSet.AdmitsAsUserWord`** — the assembly
that owns §2023:8.9 — so the grammar gate and the funnel that reports COBOL0901 cannot disagree about which
occurrences are names. It is `reservedHere` plus the migration mode: `--permissive` accepts what the edition
REMOVED, and a word §2023:8.9 took away is exactly that (`ConstructAvailability.Removed`), so there the gate stands
down, the pre-reservation reading is restored, and the 0901 comes back as a WARNING on a program that runs. A gate
that ignored the permissive axis would turn the whole class into parse errors no severity policy can downgrade.

⛔ **BUT THE EXEMPTION IS NOT A BLANKET `Edition.Permissive ||` (kb/Work PB792).** A spelling §2023:8.9 reserves at the
compile edition AND at every older edition this compiler targets — COLUMN and DESTINATION are reserved at all four
— was never a user-defined word anywhere, so migration mode has no pre-removal reading to restore; its verdict is
`NotYetIntroduced`, an error on BOTH axes. Written as a blanket bypass the gate handed all fifty-nine gated words
back to `cobolWord` under `--permissive`, and every greedy operand list absorbed them: at `--std 2023 --permissive`
NIST **RW104A** card 024500 — `03 VALUE "DETAIL LINE " COLUMN 20 PIC X(12).`, legal because §2023:13.15.3 SR2 says
*"All other clauses may be written in any order"* — parsed COLUMN and 20 as VALUE operands, lost its §2023:13.18.14
COLUMN clause, and printed the field at column 1 with no diagnostic at all. The axis therefore routes through the
ONE `EditionSeverityPolicy`: the slot admits the word exactly where a §2023:8.9 violation here would be DOWNGRADED to a
warning, never where the policy says error. `ReservedWordMigrationGateDriftTests` pins both halves, derived from
`reserved-words.json` over every word × edition × axis, so the next always-reserved word is covered by
construction. ⚠ The report-section VALUE clause must NOT be narrowed to dodge this: §2023:13.18.63.2 format 4 prints
`{ VALUE IS | VALUES ARE } { literal-1 } …` — one or MORE literals (§2023:13.18.63.3 SR35 confines the multi-operand
form to a repeating entry) — so the operand list is greedy by design and the reservation gate is what stops it.

`reservedHere` keeps its own meaning ("is this token the reserved keyword here") for `facilityWord`
and the SPECIAL-NAMES CRT/CURSOR clause guards, which must keep recognizing their clauses under `--permissive`.
`facilityWord` guards only the bare-verb COMMIT and ROLLBACK arms (below 2023 `COMMIT.` is a paragraph header); a
declined statement that takes operands — RECEIVE, SEND, VALIDATE — is the union grammar (`wordAhead`), and the
edition pass names its introduction (kb/Work PB374, PB3148).

**The gate has NO exclusions (kb/Work PB845).** It once exempted the name-slot rows that the `functionName` rule
also lists (LENGTH, NATIONAL, BIT) as "intrinsic function names" whose `cobolWord` occurrence was the
KEYWORD-OMITTED function reference. The premise was false twice — NATIONAL and BIT are no §2023:8.11 names, and
§2023:8.3.2.1 SR5 names LENGTH among the intrinsic function names that may NOT be user-defined words — and the exemption
made all three NAMES in every slot at every edition (`INDEXED BY LENGTH`, `CLASS NATIONAL IS "A" THRU "C"` and
`SYSOUT IS BIT` compiled at 2023). The keyword-omitted `LENGTH (A)` now parses through `reservedIntrinsicArgFn`
beside SIGN and SUM (the argument group is required, so a bare LENGTH is never a function reference), which is what
let the exemption go without the five conforming 2023 goldens that gating LENGTH once broke.

**The entry-name slot yields to the clause a reserved word begins (kb/Work PB845, PB2501).** A gated word reaches
the data description entry's optional `dataName` through `reservedGatedWord`, so `05 NATIONAL PIC N(3).` parsed
both as an item NAMED NATIONAL and as an unnamed USAGE NATIONAL item (§2023:13.16.3 SR4; `[ USAGE IS ]` is optional,
§2023:13.18.60.2), and ANTLR took the name. `entryNameHere()` refuses the name reading exactly when the targeted edition
reserves the word (migration-blind: `--permissive` never changes the meaning of conforming source) AND the rest of
the entry parses as its clauses — asked of the grammar by a speculative `ParserInterpreter` parse of
`dataDescriptionBody` (a COMPLETE reading, `ReadingParses`: the parse takes every token up to the entry's period, since
`FollowSet(dataDescriptionBody)` is the period alone, which `ReadingParsesFollowDriftTests` pins), so every gated
clause-leading word (each USAGE keyword, ALIGNED, BASED, GROUP-USAGE) is covered by construction. Where the clause reading fails (`05 DEFAULT PIC X.`) the name stands and the funnel's
COBOL0901 names the word. The report group description entry's name slot is the same `dataName` rule, and §2023:13.15.2
prints the same `[ entry-name-clause ]` and `[ USAGE IS ] { DISPLAY | NATIONAL }`, so it asks the same predicate
(kb/Work PB4889: `10 NATIONAL COLUMN 1 PIC N(3) VALUE N"ABC".` drew COBOL0901). The predicate takes the rule that reads
the rest of its entry, `entryNameHere(RULE_dataDescriptionBody)` and `entryNameHere(RULE_reportGroupBody)`; that is why
the report entry's clause list is a rule of its own (`reportGroupBody : reportGroupClause*`), and
`ReadingParsesFollowDriftTests` reads every `entryNameHere(RULE_…)` the grammar writes and holds each such rule to the
period-alone FOLLOW set. The screen description entry needs no predicate: its `screenName` admits no reservation-gated word.

⛔ **A KEYWORD SLOT MAY NOT BORROW `cobolWord` (kb/Work PB693).** The gate gives `cobolWord` one meaning —
*user-defined word* — so a rule that used it to match a reserved KEYWORD that happens to carry a lexer token is
broken at exactly the editions §2023:8.9 reserves that word, and the parse-error path below then prints a FALSE
"'W' … cannot be used as a user-defined word" over a slot where the program never used it as a name. One rule
did: `validateStatusStage` (`Grammar/Core/CobolDeclined.g4`), the VALIDATE-STATUS clause's ON phrase, whose three
choice indicators FORMAT / CONTENT / RELATION are all UNDERLINED in §2023:13.18.62.2 — keywords (§2023:5.2.2), not names.
FORMAT is §2023:8.9-reserved from 2002 and does have a token (the FD FORMAT clause, §2023:13.18.24), so `ON FORMAT …`
became a parse error at 2002+ instead of the declined-facility COBOL1708. **The fix is a token arm in the
BORROWING rule, never an exclusion from the gate** — the word is reserved, and every other slot must keep
rejecting it. **⛔ THE SWEEP THAT FOLLOWED THAT SENTENCE WAS SCOPED WRONG, AND THE CORRECTION IS kb/Work PB704.**
It read: "FORMAT is the ONLY §2023:8.9-reserved word carrying a lexer token that any rule expects `cobolWord` to match
as a keyword. Every other keyword the grammar routes through `cobolWord` — LOCALE, ORDER, CLASSIFICATION,
ATTRIBUTE, UCS-4/UTF-8/UTF-16, RELATION, NONE, RECEIVED, COBOL — is §2023:8.10 context-sensitive or unclassified by
the standard, has NO lexer token, arrives as IDENTIFIER, and no gate can reach it." Two halves of that are FALSE.
LOCALE, ORDER, COBOL, NESTED, SYSTEM-DEFAULT and USER-DEFAULT are §8.9-RESERVED, not context-sensitive
(`reserved-words.json`), and **"no gate can reach it" was never measured**: the reservation GATE inside
`cobolWord` cannot reach an IDENTIFIER, but the §2023:8.9 FUNNEL can and does — `VisitCobolWord`'s `CheckedTokenTypes`
holds `IDENTIFIER` and screens it POSITION-BLIND, precisely because the 2023 additions all lex as IDENTIFIER. So
having no token is not safety, it is the SAME defect by the other route, and `SORT … WITH DUPLICATES IN ORDER`
(§2023:14.9.40.2) was refused as a user-defined-word use at 2002/2014/2023 for two trains
(`feedback_reachability_is_measured_not_deduced`). **The sweep's real axis is "is this word §2023:8.9-reserved at any
edition", never "does it carry a token"**, and the fix is the same either way: the word becomes a lexer token
with a `cobol-words.json` nameSlot row, so the reservation gate + `reservedGatedWord` keep the NAME slot correct
at every edition and the KEYWORD slot never enters `cobolWord`. ORDER took that shape at PB704 (retiring the
`orderTableAhead()` text predicate and the funnel's ORDER TABLE slot exemption with it).

⛔ **A KEYWORD THAT CANNOT TAKE A TOKEN RIDES `formatWord`, NEVER `cobolWord` (kb/Work PB764).** Some keywords
cannot become tokens: LOCALE must stay a bare word inside `LOWER-CASE(x LOCALE …)`, which
`IntrinsicBinder.KeywordWordOf` reads by text, and the LC_ categories and CLASSIFICATION are §2023:8.10
context-sensitive. Until PB764 each §2023:8.9-reserved one (LOCALE, NESTED, COBOL, SYSTEM-DEFAULT, USER-DEFAULT) reached
the funnel as a `cobolWord` and was held off it by a NAMED exemption in `VisitCobolWord` — six `ctx.Parent is`
arms and an ancestor walk, a hand list and therefore the next PB704. They now parse through the shared rule
`formatWord : IDENTIFIER` (`CobolParserCore.g4`), the twin of `reservedGatedWord`: the funnel visits `cobolWord`
only, so it never meets a `formatWord` BY CONSTRUCTION, and the list is gone. The recognizing predicate stays at a
LEFT EDGE, in one of two shapes: the enclosing clause's own text predicate where the slot is only the keyword
(`localeClause`, `pictureLocalePhrase`, `characterClassificationClause`, `setLocaleStatement`), or a
literal-argument `{wordAhead("NESTED")}?` on the keyword arm of a brace that offers the keyword OR a name
(`callAsPhrase`, `entryConventionName`, `localePhrase`, `setLocaleSource`, `alphabetLocalePhrase`). Never a rule
parameter: a predicate that reads `$w` is context-dependent and ANTLR cannot evaluate it while predicting from an
enclosing rule. The NAME arm of each brace stays `cobolWord`, and that split exposed two slots the ladder had
exempted WRONGLY: `entry-convention-name-1` and `external-locale-name-1` are SYSTEM-NAMES (§2023:8.3.2.3.1), and §2023:8.3.2.1
rule 1 forbids a reserved word there exactly as in a user-defined word, so `LOCALE L1 IS USER-DEFAULT` is now
COBOL0901 (`conformance:cases/8.3.2-COBOL-words/pb764-reserved-word-as-system-name`). What the funnel still lets pass is
NON-positional only: a bare §15 function-argument phrase word, a construct declined whole
(`DeclinedFacilityPass.EnclosingDeclinedConstruct`, its set drift-tested against `CobolDeclined.g4`'s entry points),
and the EXCEPTION-OBJECT / DEBUG- registers. `FormatWordDriftTests` derives the tokenless §2023:8.9-reserved words from
`reserved-words.json` and the lexer, parses every enabled positive golden that writes one at its own edition, and
fails on any such word that reaches `cobolWord` outside those allowances — so a new format that borrows
`cobolWord` for its keyword fails even if a ladder arm is re-grown to silence its golden. The §2023:8.10
context-sensitive keywords in a keyword-OR-name slot (ATTRIBUTE, RELATION, UCS-4/UTF-8/UTF-16) may still ride
`cobolWord`: §2023:8.9 never reserves them, so the funnel is inert for them. The computer paragraphs' old word sink
(`computerAttributes`) is gone (kb/Work PB830, §3.10): their residue is the `unrecognizedClause` error
production, and their deleted '85 clauses are modelled rules.

⛔ **A NAME SLOT IS `cobolWord`, NEVER A BARE `IDENTIFIER` — the converse of the rule above (kb/Work PB2721, PB2732).**
A user-defined word is DECLARED through `cobolWord` (`dataName`, `programName`, the SELECT file-name), and §2023:8.3.2.1 SR3
lets a §2023:8.10 context-sensitive word be one outside its construct, so every slot that REFERENCES or DEFINES such a
word admits the same set — `cobolWord`, whose keyword-token arms (CAPACITY, CYCLE, BYTES, …) IDENTIFIER does not
reach. Two reference slots were bare IDENTIFIER: `typeClause` (type-name-1, so `01 CAPACITY TYPEDEF …` declared a
type `TYPE CAPACITY` could not name) and `functionName` (function-prototype-name-1, so `FUNCTION-ID. CAPACITY.` could
not be named in REPOSITORY or after FUNCTION). `functionName` is now `cobolWord | intrinsicKeywordName`, the second
holding the reserved intrinsic-function-names with their own tokens; `TokenRetypes` reads `intrinsicKeywordName`
for the keyword-omitted call's subscript trigger. And a DEFINING slot is a word, never a reference: the OCCURS
INDEXED BY index-names were a `dataReferenceList`, so `INDEXED BY IX OF G` compiled and declared `IXOFG`; they are
now `indexNameList : cobolWord (COMMA? cobolWord)*`, and a qualifier or subscript is the syntax error §2023:13.18.38.2's
`{ index-name-1 } …` makes it. `UserWordSlotDriftTests` reads every parser `.g4` and fails on a bare `IDENTIFIER`
outside the argued keyword, system-name and word-run sites (`formatWord`, `enterOperand`, `residueOpening`, a
predicate-led keyword, the tokenless-keyword alternatives it names with their reason).
**A REFERENCE to a gated word is answered by the parse-error path.** The gate leaves no name-slot alternative for
`DISPLAY CONSTANT.` at `--std 2002`, and a source that fails to parse never reaches the bound-tree funnel. So the
error strategy's one report path (`CobolErrorStrategy.Report`, through `ReservedWordUse`) asks the parser whether the
offending token is reservation-gated (the generated `CobolLexerWordSet.IsReservationGated` set) and still rejects at this
edition (`CobolParserCoreBase.ReservedUserWordViolation`), and reports COBOL0901 with the ONE message
`ReservedWordSet.UserWordViolationMessage` owns, in place of its own diagnosis of the token. The cause is named in
reference slots too, which the funnel deliberately never screened. It is named ONCE per occurrence of the word: ANTLR
can raise TWO syntax errors on one offending token (the prediction failure and the strategy's recovery message), and
`CobolErrorListener` drops a second COBOL0901 at the same token, because §2023:8.3.2.1 SR1 is broken once by one
occurrence.
⛔ **But only a USE as a user-defined word breaks §2023:8.3.2.1 SR1 (kb/Work PB4132).** Where §2023:8.9 reserves the word the token
IS its keyword, so COBOL0901 is the report only where a user-defined word could stand at the token
(`OffendingPosition.TakesAUserWord`: the parse where it stands takes an `IDENTIFIER`, the type the gate retypes a free
word to; or the construct the parser closed just before it would, `MOVE 1 TO W-N CONSTANT W-K`; or a separator period
would let the sentence starting at it follow, a paragraph header), and not where the token is an explicit scope
terminator no open statement owns (hint 13, COBOL0306) written where a statement may end
(`OffendingPosition.AStatementMayEndBefore`: the position takes a period, a statement start or a scope terminator).
END-ACCEPT, END-DISPLAY, END-RECEIVE and END-SEND are gated, because §2023:8.9 leaves each free at some edition, and the
syntax-error listener used to re-code every error on them to COBOL0901 after the strategy had named the terminator, so
`MOVE 1 TO W-N END-DISPLAY.` was told the word "cannot be used as a user-defined word"; it now draws the COBOL0306 a
stray END-ADD draws (§2023:14.5.3.2), while `DISPLAY END-RECEIVE.` (a DISPLAY still waiting for its operand, no terminator
can stand) keeps COBOL0901. A misplaced phrase word where no user word can stand (`READ F ADVANCING ON LOCK RETRY 3
TIMES`: the READ has ended) keeps the strategy's own refusal, COBOL2269. At the start of a sentence a reserved word could
also be read as the name of a paragraph or section header, the two definition slots `reservedGatedWord` reaches through
`procedureName`, and for a gated word that was the only reading the prediction had: `END-DISPLAY MOVE 2 TO W-K.` became
a header missing its period, refused at MOVE ("A period may be missing"), and the period that advice adds made it a
reserved paragraph-name. So `paragraphName` and `sectionName` carry `{procedureHeaderHere(DOT|SECTION)}?`: a word §2023:8.9
reserves here is the header's name only where the header's period (§2023:14.4.3) or SECTION follows it. A written header
(`END-DISPLAY.`, `RECEIVE SECTION.`) still parses and draws the funnel's COBOL0901 for its name (a COBOL-85 paragraph
so named, compiled where the word is reserved); anywhere else the word fails AT itself and the decision above names it,
COBOL0306 for a stray terminator and COBOL0901 for a word whose header's user word stands there (`CONSTANT MOVE 1 TO
W-N.` at 2002). `ParseRecoveryTailTests` sweeps every terminator after a statement and at both sentence starts, and
every gated terminator in the same places at every other edition that reserves it, read from the ATN.

⛔ **AN OPERAND WHOSE INTRODUCING WORD IS OPTIONAL MAY NOT SWALLOW THE NEXT CLAUSE (kb/Work PB848).** §2023:13.18.60.2
prints `POINTER [ TO type-name-1 ]`, `FUNCTION-POINTER TO function-prototype-name-1` and
`PROGRAM-POINTER [ TO program-prototype-name-1 ]` with TO NOT underlined (rendered, folio 503), so by §2023:5.2.3 the
operand may follow the usage keyword directly. With TO omitted the operand slot is a bare `cobolWord` at the END
of a clause, so it would swallow any keyword that both BEGINS a §2023:13.16.2 data-description clause and reaches
`cobolWord`. **The reservation gate above does not settle that on its own**: it admits a clause keyword wherever
the keyword is not reserved (an older edition, `--permissive`), and it deliberately EXEMPTS the §15 function names
— and BIT and NATIONAL are also bare USAGE keywords, so `01 P USAGE POINTER BIT.` bound BIT as a type-name. That
was MEASURED, not reasoned: a first cut dropped the guard after PROPERTY (gated) proved safe without it, and the
drift test then failed on BIT; a second cut that excluded only clause-LEADING words then let
`USAGE POINTER HIGH-ORDER-RIGHT` bind the endianness phrase (UsageClausePhraseDriftTests caught it). So the
TO-less arm is `{pointerOperandHere()}? cobolWord`, a LEFT-EDGE predicate (`CobolParserCoreBase`) refusing a word
that is the KEYWORD of what follows the usage IN THIS ENTRY — the USAGE tail phrases and the entry's next clause —
**walked off the generated ATN from the pointer rule's end through the parser's live rule-invocation stack**
(`KeywordContinuesFrom`, the one question `keywordContinuesHere` asks at a list's end), never a hand list, so a
clause or USAGE phrase added to the grammar is excluded automatically. ⛔ It is never the context-free
FOLLOW(`usageKeyword`) (kb/Work PB4235): the usage clause is a clause of the data description entry, the report
group description entry AND the screen description entry, and that union refused the thirteen §2023:8.10 screen words
(AUTO, BELL, SECURE …, context-sensitive in the "screen description entry", user-defined words elsewhere by
§2023:8.3.2.1 SR3) as a data entry's type-name with a false COBOL1941. Reading the rule's END as the slot's exit holds
because the optional operand is each pointer rule's last element, and it gives the same answer in prediction and in
the inline check. `PointerUsageOperandDriftTests` (Unit) derives each entry's OWN follow of a usage keyword from the
ATN along that entry's rule chain and, for EVERY word `cobolWord` admits, parses
`USAGE {POINTER|PROGRAM-POINTER|FUNCTION-POINTER} W` in that entry (the data entry at every edition) and demands the
operand exactly when W does not follow; it also holds the last-element shape. The binders read the OPERAND's presence, never the TO token's (`DataBinder`:
the §2023:13.18.60.3 SR18/SR19 screen and FUNCTION-POINTER's mandatory operand). The same
REQUIRED-INSIDE-AN-OPTIONAL-GROUP shape was OBJECT REFERENCE's `(FACTORY OF)?`, whose OF is also unstressed on
folio 503; it is `(FACTORY OF?)?` now. Both are pinned by `OptionalWordSubsetDriftTests` rows, the guard the gates
run: `audit_grammar_optional_words.py` judges each group as a unit of its own and so reports a word required
inside an optional group (kb/Work PB715), but it measures the private PDF and runs in no gate. A bracket whose
words are ALL plain is written as every spelling of each alternative — `reportPageClause`'s `PAGE (LIMIT IS? | IS |
LIMITS ARE? | ARE)?` for §2023:13.18.39.2's `[ LIMIT IS | LIMITS ARE ]` — and the audit judges such a flat group on its
whole language (kb/Work PB3751). A word the grammar must demand because only a later phase can tell its omission
apart (the VALUE clause's `IN alphabet-name-1`, decided by symbol in `DataBinder.RangeAlphabetPhraseOf`) carries an
`// audit:optional-word <WORD> decided-by <Type>.<Member>` line in its rule, which the audit checks and reports as
DECIDED. Optional words are judged within EACH format (§2023:8.3.2.4.3): RECEIVE's CONTINUE phrase leaves AFTER and
SECONDS plain on its own page while the CONTINUE statement's format rules both, and each rule follows its own.

The same audit asks the INVERSE two questions (kb/Work PB2024), the under-rejection side: a word the grammar lets be
LEFT OUT (`X?`, an optional group or rule) that the format demands, and a word the grammar lets be WRITTEN AGAIN
(`+`/`*`) that the format prints once. Underlining alone cannot answer either: §2023:5.2.2 makes an underlined keyword
required "subject to the conventions specified in 5.2.6", and a bracket or a choice indicator legitimately makes
one omissible (MULTIPLE in `[ WITH LOCK ON [ MULTIPLE ] … ]`), while §2023:5.2.7 repeats only the portion between the
bracket or brace pair before an ellipsis. So `scripts/spec/figure_options.py` reads the OPTION STRUCTURE of each
printed format — every word with the brackets, choice indicators and braces that hold it, paired from the same
measured delimiters `render_figure.enclosures` draws the transcription's figures from, plus the one-line delimiters
set as text — and the audit joins it per alternative: a word omissible in an alternative is a candidate when every
printed occurrence of a word the alternative demands stands in sequence with an underlined occurrence of it that no
bracket or choice indicator holds apart (`required-word`); a repeatable word is a candidate when no printed
occurrence lies in a repeated portion or among choice indicators (`repeated-word`; §2023:5.2.6.4's "one or more … in any
order" can only be spelled as a repetition, and its "each once" is a later phase's). A later phase that refuses the
omission or repetition is named the same way the optional-word decision is, `// audit:required-word <WORD> …
decided-by <Type>.<Member>` and `// audit:repeated-word …` (several words may share one line): SUBTRACT's FROM
(`ArithmeticBinder.BindSubtract`), SEND's END-SEND (`MessagingBinder.ScreenSendRequiredPhrases`), CONTROL's
FINAL and the PAGE clause's phrases (`ReportSectionBinder.BindReportDescriptionClauses`), OCCURS DYNAMIC's phrases
(`DataBinder.NarrowToDataDivisionFormats`). Its known catches, replayed as a control run, are PB755 (`LOCK ON?`),
PB756 (`ALTERNATE RECORD?`) and PB1183's shape (`unstringIntoPhrase+`). A compiler directive's format (§2023:7.3, "IF
directive") is the preprocessor's and is never joined to a parser rule that shares its keyword.

The audit runs on the scanned 1985 standard too (`--edition 1985`, its formats read from the transcription's decided
drawings), and three things it learned there (kb/Work PB4929) hold for every edition. **A required choice is one
slot**: what an alternative demands is the sequence of slots it fills (`_slots`), a required `( A | B )` deleted
whole, and a choice with an arm that writes no word (`(cobolWord | literal | IS)+`) fills none, so VALUE OF's IS, PAGE's
`LINE`/`LINES` and SYMBOLIC CHARACTERS' `IS`/`ARE` are no longer reported where a sibling alternative already spells
the omission. **A construct is all of its printings**: §1985:VIII.2.6.3 GR1 prints the Relative I-O RERUN clause as "a
subset of the RERUN clause for the Sequential I-O module", so a scan's format is read together with every printing
of its construct (`construct_of`: a statement by its verb, anything else by its whole title), as one band of a vector
edition holds every format of its clause. **An edition gate is a later phase that decides one edition's format**: the
marker takes the editions after the member, `// audit:required-word AFTER PROCEDURE decided-by
VersionConformancePass.VisitUseStatement at 1985`, decides that edition's candidates alone and is found dead by a full
run of that edition (USE's AFTER and PROCEDURE, PERFORM's BY, SET Format 4's repetition). And the drawing reader pairs a
delimiter typed at the head of one line with the closer that ends its portion lines later (`figure_reading.spans`,
1985 EVALUATE's `{{WHEN` and `[ALSO`): such a pair holds the text between its delimiters in reading order. The 1985 run
reports no candidate.

⛔ **Why this is generated and not written by hand (kb/Work PB300, CLAUDE.md rule 5).** The second half used to be
a hand-written list of two words inside `CobolData.g4`'s `dataName`, paired with a hand-written
`ctx.COMMIT() ?? ctx.ROLLBACK()` extraction in the funnel — three places naming the same set. It had already
rotted: CRT and CURSOR were reservation-gated by kb/Work PB301 and added to neither, so `01 CRT PIC X.` at
`--std 2002` answered a parse error that never named §2023:8.9. Then the GATE SET itself was a hand-set
`reservationGated` row property, and **fifty-one further §2023:8.9-straddling words never got one** — UNLOCK among
them, so a period-less `UNLOCK F1` after a `MOVE` was swallowed as two more receivers and legal COBOL-2002 source
was rejected (kb/Work PB693). Deriving the set killed the flag: `gen-cobol-words.ps1` now THROWS if a
`reservationGated` property reappears in the JSON. `reservedGatedWord`'s alternatives are all single
tokens, so the funnel reads the subrule's own text and needs no list either. `dataName` holds no PROCEDURE
alternative: §2023:8.9 reserves the word at every edition, so §2023:8.3.2.1 SR1 keeps it out of the slot, and NC205A's `77
PROCEDURE` continues on its next line as `DIVISION`, the one word PROCEDUREDIVISION (kb/Work PB4706).

⛔ **WHICH READING WINS WHEN A WORD COULD BE AN OPERAND OR THE NEXT KEYWORD — ONE derived predicate (kb/Work
PB805).** A greedy operand list whose items bottom out at `cobolWord` absorbs any keyword token `cobolWord`
admits, and the construct that keyword begins vanishes. The answer used to be per word and per list — PROPERTY
in two VALUE loops, DEFAULT in INITIALIZE, five phrase words in DELETE FILE — and ALL(*) lookahead luck
everywhere else, so under `--permissive` (which restores GROUP-USAGE as a user word) `01 G VALUE N"AB"
GROUP-USAGE NATIONAL.` lost its §2023:13.18.29 clause. Now the ONE predicate `{!keywordContinuesHere()}?`
(`CobolParserCoreBase`) stands at the left edge of the body of each loop that can take a name and end at a keyword
(21 loops of 17 rules; kb/Work PB6811 moved it there from the 67 keyword alternatives of `cobolWord`, because ANTLR's
LL(1) analysis gives up on any decision whose alternative reaches a predicate at its left edge, and every decision whose
alternatives can begin with a name reaches `cobolWord`). ANTLR hoists it into the loop's decision; there it walks the
ATN from the loop's EXIT through the live rule-invocation stack and ends the list when the lookahead is one of the
keyword words `cobolWord` offers (`ParserGrammarFacts.IsKeywordNameToken`) and can be matched as a KEYWORD of what
follows (`cobolWord` and `reservedGatedWord` count as name positions, not keyword positions). The rule it implements: §2023:8.3.2.1 SR1
(a reserved word is never a user-defined word) and 3) (a context-sensitive word is a keyword inside its
construct). A §2023:8.9-straddling word reaches such a list only as the IDENTIFIER the token-level gate made of a
DECLARED free word, so it is simply one more operand (`DISPLAY "A=" ALTER` at 2002); undeclared, it is still its
keyword token, `cobolWord` does not offer it, and the union grammar's named edition gate answers
(`DISPLAY X END-DISPLAY` at 85). `declareName` (a grammar action on `dataName` and the SELECT file-name) remains
only for the §15 function-name words BIT/LENGTH/NATIONAL, which are `cobolWord` alternatives by the gate's one
exclusion. A predicate-free `cobolWord` is one set of tokens, which ANTLR's deserializer inlines into every call site (`ATNDeserializer.InlineSetRules`):
the ATN has no call of it, and a set that holds `IDENTIFIER` is a NAME SLOT (`ParserGrammarFacts.IsNameSlot`), never a keyword the rule spells,
so facts that ask what a rule spells (`ScopeTerminators`, `ReservationGateRewriter.RuleSpells`) skip it, and `UnguardedFirst` does not enter the
name rules. Its generated method matches that set inline, and a mismatch there is refused unrepaired
(`CobolErrorStrategy.RecoverInline`: an `InputMismatchException`, never ANTLR's single-token insertion, which would conjure a
name wherever what follows may follow one and report "missing token before"), as it was while the alternatives were predicted.
`PredicatedDecisionDriftTests` caps the decisions whose lookahead reaches a predicate. `OperandListKeywordDriftTests` derives from the ATN the loops that need the predicate and holds that each carries it
(the four whose body begins with those words as keyword tokens of its own are exempt by rule), bans hand-written
`TokenStream.LA(` guards in the parser grammar and proves the GROUP-USAGE family over its derived population.

`CobolWordsDriftTests` asserts the generated grammar fragments match the JSON (parallel to the existing
`ReservedWordsDriftTests`), and `CobolWordsG4_ReservationGate_Is_Derived_From_Section89` RECOMPUTES the step-4b
derivation independently — from `reserved-words.json` and the `functionName` rule, never from the grammar it is
checking — then pins set-equality in BOTH directions against the emitted `reservedGatedWord`, that none of it is
a `cobolWord` alternative, that no `userWordHere` predicate survives in the generated grammar, plus the confidence
alignment the generator throws on (a gated word must be a high-confidence row, or the grammar would reject where
the conservative funnel stays silent). A word reserved at EVERY edition is gated too: §2023:8.9 never frees it, so the
token-level gate never retypes it and the declaration half carries the whole job. Result: adding a context-sensitive keyword — a
reservation-gated one included — is a **one-line JSON edit**; the lexer HashSet, the two parser rules, and the
reserved-word funnel can no longer silently disagree.

⛔ **A DECLINED MODULE TOKENIZES ITS WORDS, AND OWES EVERY ONE OF THEM A `nameSlot` ROW (kb/Work PB301).** This
compiler declines Annex A.4.2 (screen handling) by TOKENIZING the module's words, so the refusal can name itself
(COBOL1560 / COBOL1707) instead of drawing a generic parse error — but §2023:8.3.2.1 SR3 ("Context-sensitive
words may be used as user-defined words and system-names in contexts other than the language construct in which
they are defined") means a lexer token is not a reservation, and the fifteen §2023:8.10 screen words are legal
user-defined words at EVERY edition while the seven §2023:8.9 ones (COL, COLS, COLUMN, COLUMNS, CRT, CURSOR, SCREEN)
are barred only where §2023:8.9 reserves them — all but COLUMN from 2002. Declining a module may cost the user its
constructs; it may never cost the user its words. So each of the 22 carries a `nameSlot` row and the §2023:8.9 seven
ride the derived gate above, and the SPECIAL-NAMES pair is gated the other way too: `crtStatusClause` /
`cursorClause` are `{reservedHere("CRT")}?` / `{reservedHere("CURSOR")}?`, so `SPECIAL-NAMES. CURSOR IS FOO.` at
`--std 85` stays the §2023:12.3.7 implementor-switch entry it is instead of drawing a screen verdict.
**The population is DERIVED, never listed** (CLAUDE.md rule 5): `ScreenFacilityConstructDriftTests` reads
`CobolScreen.g4` plus the SPECIAL-NAMES screen clauses, joins them against `CobolLexer.g4`'s single-literal
tokens, keeps what §2023:8.9 leaves free at ≥ 1 edition, and asserts (a) every member has a `nameSlot` row and
(b) every rule `ScreenFacility` refuses — read off its `Report*` context-parameter types — is either in
`CobolScreen.g4`, in the named external pair, a `screenClause` alternative shared with the data description
entry, or explicitly excluded. Each external rule is scraped BY NAME and must be found: a length-only guard was
an OR over the two rules and left the whole gate green when one was renamed. The same shape is what any future
declined module owes its words.

**3.3b SUBSCRIPT-mode vocabulary (D9 partial).** The SUBSCRIPT mode stays (the `x(i)` vs `(a+b)`
disambiguation genuinely needs lexer-mode context and cannot be cleanly expressed in the parser given
COBOL's grammar), but the *duplicated* literal/operator token bodies are factored into a shared lexer
fragment `fragment` rule set (`NUM_BODY`, `STR_BODY`, `NAT_BODY`, `BOOL_BODY`, `NAME_BODY`) referenced by
both the DEFAULT tokens and the `SUB_*` tokens, so `"-15.6"` / `N"AB"` tokenization rules exist once. This
removes the "keep SUB_* in sync with DEFAULT" hazard without touching the mode-switch strategy.
**The trigger is narrowed per compile (kb/Work PB1465).** `CobolLexerWordSet.DataNameTokens` is edition-blind — every word that
is a user-defined word in SOME edition — so `TokenRetypes.PrimeLexer(lexer, edition)` hands the lexer the
trigger tokens whose word the edition RESERVES (§2023:8.9 at the edition's year, `--permissive` off) and the program
has not DECLARED (`ReservedWordSet.AdmitsAsUserWord` for the strict edition, §2023:8.3.2.1 SR1), minus the parser's
`intrinsicKeywordName` first-set (the reserved intrinsic-function-name tokens; a keyword-omitted intrinsic call keeps its capture, §2023:8.4.3.2.3 SR2). A '(' after such
a word groups: `IF BZ B-OR (BW B-AND BW)` at 2002+ parses by §2023:8.8.2 Table 4. Under `--permissive` the word's
legacy reading is the PROGRAM's declaration of it (kb/Work PB1669): the parse finds declarations (the §2023:8.9
gate's `FreedReservedWords`, which `--permissive` also fills for a reserved word it admits), and when a found
declaration changes which '(' open a SUBSCRIPT (`TokenRetypes.LexesDifferentlyFrom`) `Frontend.LexAndParse` lexes
and parses the text again with the word declared — so a legacy table `B-OR (1)` still subscripts beside an
undeclared B-AND operator that takes a parenthesis. A program that declares no reserved word parses once. The
binder-side subscript re-parse (`ReferenceResolver.SplitSubscriptTokens`) is addressed by the binder
rearchitecture (structured `Place` path segments), not here; the frontend's contribution is to preserve the
captured token run faithfully.

**3.3c Mode inventory:** DEFAULT, PICMODE and COMMENT_MODE (the SUBSCRIPT mode is gone, kb/Work PB2113, §9).
⛔ **Every mode is TOTAL, and a lexer error is a diagnostic (kb/Work PB4233).** DEFAULT ends in its one-character
`ANY_CHAR`; PICMODE takes the separator period where the picture character-string should be (`PIC_PERIOD`, the DOT
token, which ends the mode) as well as the character-string itself; COMMENT_MODE takes every character. Without
`PIC_PERIOD`, `01 X PIC.` matched no PICMODE rule, ANTLR's default console listener printed the error outside the
diagnostics, the period was dropped and the mode stayed open, so the next line's `X(3)` became the entry's picture
and the program compiled. Every `CobolLexer` the front end creates carries a listener of its own: the main lex
`LexerErrorListener` (reported, from the LAST lexer of the debugging-line loop only, as COBOL5704 — a compiler defect,
never a diagnosis of the source), a fragment lex `FragmentParse`'s flag and the keyword probe `CobolKeywordTokens`'
counter. `LexerDfaCacheDriftTests`' warm-up lex of the suite's sources runs through `LexerErrorListener` and holds
the lexer to reporting nothing on them (the one suite lex for both questions, branch review R1-2);
`LexerTotalityDriftTests` holds the PICMODE period and the listener.
**PICMODE's separators are the separator space's (kb/Work PB5867).** Before the character-string `PIC_WS` skips the
separator space in each of its spellings: a space, a line end, and a comma or semicolon immediately followed by one
(§1985:IV.4.2.1 SR2, §2023:8.3.5 SR2: they "may be used anywhere the separator space is used"), so `PICTURE; 9(3)` and
`PIC, 999` lex the string after the separator, while `PIC ,999` (no space after the comma) is the string `,999`.
After it `PIC_STRING`'s action (`OnPictureString`) gives back a trailing separator, and when what is left is the word
IS (`PICTURE IS, X(2)`, where the match `IS,` outran `PIC_IS`) hands it to `OnPictureIs`, the one decision about an IS
in the mode. `LexerTotalityDriftTests.ASeparatorCommaOrSemicolonBeforeThePicture_IsTheSeparatorSpace` holds both.

**3.3e ⛔ The lexer carries NO semantic predicate — context the lexer needs goes in an ACTION (kb/Work PB1715).**
ANTLR 4.13.2 caches a mode's start state only when no predicate is in its closure (`LexerATNSimulator.MatchATN`),
and never caches a DFA edge whose target passed through one (`AddDFAEdge` returns before storing the edge), so a
token that reaches a predicate re-runs ATN simulation — and re-adds its DFA state under `lock (dfa.states)` — on
EVERY occurrence. Six left-edge predicates in DEFAULT mode did that to every token of every compile, which made
the lexer most of a check-only compile's time and serialized parallel compiles on the one lock
(`DESIGN-test-build-ci.md` §3.14.5 M6). Each context-dependent rule now matches unconditionally and its action
decides what the match is:
- `DEFINED` (§2023:7.3.8.4.4) has no rule: it is a VIRTUAL token (the `tokens { }` block, beside `FNARG_LPAREN` /
  `FNARG_RPAREN`) that `IDENTIFIER`'s action retypes when the lexer is primed for a compiler-directive expression.
  ⚠ A literal rule `'DEFINED' {retype}` would lex the same tokens but publish the literal name `'DEFINED'`, and the
  vocabulary's literal names MEAN "the lexer makes this word a keyword token" to `CobolKeywordTokens` (the
  `>>COBOL-WORDS` word → token map) and `CobolWordsDriftTests` — a token-context keyword must never publish one;
- `FNARG_SEPARATOR` matches the §2023:8.3.5 SR2 comma/semicolon-space separator everywhere and `Skip()`s it outside a
  function-argument region (the unpredicated `COMMA_SEP` twin it needed is deleted);
- the `FN_SIGNED_*` twins match `[+-]` + a numeric body, one twin per body (integer, decimal, comma decimal, float,
  comma float; the comma-decimal body exists only for its twin, because the UNSIGNED comma decimal assembles in
  `numericLiteralCore` from contiguous tokens — kb/Work PB2506; `SignedLiteralShapeDriftTests` holds every body and
  every parser-assembled shape to a twin), and `OnSignedLiteral` keeps the signed literal where
  `SignedLiteralCanStart` holds (§2023:8.3.3.3.2 SR2 / §2023:8.7.1); elsewhere it cuts the token back to its one-character
  sign (`PLUS`/`MINUS`, the column restored) and the lexer resumes at the digits — exactly the two tokens the
  predicate-false path lexed.
`LexerDfaCacheDriftTests` holds the invariant over the suite's sources (a private DFA; after a warm-up pass, no
ASCII character of a re-lex leaves the cached DFA and every mode has a cached start state). A character above 127
has no DFA edge in ANTLR (`MAX_DFA_EDGE`) and the EOF transition is never cached; both are reported, never asserted.

**3.3d The ALL figurative's literal-1 (kb/Work PB71, 2026-08-18; PB1627, 2026-09-26).** `figurativeConstant`'s
Format-6 arm is `ALL allLiteral`, where `allLiteral : concatenationExpression | quotedLiteral` — ONE arm for the four
literal kinds §2023:8.3.3.6.3 SR2 admits (alphanumeric plain or hexadecimal, national
N/NX, boolean B/BX), and literal-1 "may be a concatenation expression", which is THE `concatenationExpression`
rule below, operands and all. Two load-bearing decisions: (1) `nonNumericLiteral` lists `figurativeConstant` BEFORE
`concatenationExpression`, because `ALL "A" & "B"` is genuinely ambiguous between "ALL over the concatenated
literal-1 AB" (legal, SR2) and "a concatenation whose first operand is the figurative ALL "A"" (illegal, §2023:8.8.3.2
SR1) — ANTLR resolves a true ambiguity toward the lower alternative, so the legal reading wins, while `"X" & ALL
"A"` still parses as a concatenation and is rejected COBOL1541 by `ConcatFolder`. (2) Every binder consumer
reads literal-1 through ONE reader, `ConcatFolder.FoldAllLiteral` — the procedure-division figurative binder
(`ConcatFolder.AllLiteral(Folded)`), the boolean channel and its routing predicate, the VALUE reader
(`RawValueOperandText`) and the SPECIAL-NAMES ALPHABET/CLASS literal phrase — so literal-1 is folded, classed and
screened identically everywhere. It resolves all three written shapes: a quoted literal; a concatenation expression,
through the same pairwise `Walk` as every other concatenation (so `ALL "A" & SPACE`, `ALL "A" & K` and `ALL "A" &
STAR` are legal — §2023:8.8.3.2 SR1 admits figurative operands, §2023:13.10.3 SR2 a constant-name); and a constant-name
written alone, which parses as the `ALL cobolWord` arm (the parse cannot tell it from a symbolic-character) and
is resolved as Format 6 before the Format 7 readers see it. With a reporting context it asks SR2 — COBOL1648 for
a zero-length literal-1 (structurally: contiguous delimiters, never "decodes to nothing"), COBOL2491 for a
constant-name standing for a numeric literal — and every §2023:8.8.3.2 rule of a concatenated literal-1; the
per-position diagnostic dedup keeps a figurative read at two sites to one report. The 2002 gate of a national or
boolean literal-1 is the literal token's, `LiteralScreen.GateFormat`, position-blind like every literal-format gate
(kb/Work PB5416; the version pass's statement-scoped `VisitFigurativeConstant` arm is gone), the `&` gate is
`VisitConcatenationExpression`'s, on recognition, and the §2023:8.3.3 literal-token rules are LiteralScreen's. The rules
moved to the binder because they need the program's constant-names, which the parse walk has not got (the version
pass used to ask them over a quoted-only operand list — kb/Work PB1393's arm, PB1627).

**The quoted literal (kb/Work PB2725, 2026-11-23).** `quotedLiteral : STRINGLIT | HEXLIT | NATLIT | BOOLLIT` is the ONE
rule that admits a delimited literal: `nonNumericLiteral`, `concatOperand`, `allLiteral` and `residueLiteral` name it,
never the four tokens. Its one reader is `Parsing.QuotedLiteral` (`Of` a `quotedLiteral` node, `In` a
`nonNumericLiteral`), which takes the class and format from the written prefix (`CobolLiteral.FormOfToken`, the same
prefix-to-class map `CobolLiteral.ClassOf` reads) and the value from `CobolLiteral.Decode`; the compiler's
`ConcatFolder.Folded.Of` and `ConcatFolder.CategoryOf` turn it into a category. No consumer asks the token kind, so a
new literal token or prefix is one edit to the rule or to `CobolLiteral`.

**The `&` operand and its class (kb/Work PB1406, 2026-09-26).** `concatOperand : quotedLiteral | figurativeConstant |
predefinedNull | cobolWord`. The `cobolWord` arm is how §2023:8.8.3.1's literal-1 / literal-2 admit the two
WORDS that stand for a literal — a constant-name (§2023:13.10.3 SR2) and a symbolic-character, a figurative constant by
§2023:12.3.7.4 GR11a — which the parse cannot tell from a data-name, so the arm admits any word and
`ConcatFolder` resolves it through its `LiteralEnvironment` (COBOL2473 for a word that stands for no literal;
COBOL2474 for a symbolic-character operand in a §2023:12.3.7.3 SR11 SPECIAL-NAMES literal). `&` appears in no
other rule, so a word followed by `&` in a position that also admits an identifier is predicted as a
concatenation by one token of lookahead. The grammar still FLATTENS the left-recursive format to `operand (&
operand)+`; `ConcatFolder` folds the class back pairwise, left to right (§2023:8.8.3.3 GR1 a/b/c per pair), so `SPACE &
SPACE & N"AB"` is the alphanumeric expression `SPACE & SPACE` concatenated with a national literal — COBOL1540 —
never a chain classed by its first non-figurative operand. Every fold site names its `LiteralEnvironment`
(`Program`, `SpecialNames(nationalPhrase, sr11)` or `Unscoped`): the environment carries the HIGH-/LOW-VALUE
characters of the position (the program collating sequences outside SPECIAL-NAMES, §2023:12.3.7.4 GR10's native
extremes of the clause's NATIONAL phrase inside it) and the constant-name / symbolic-character tables, and its
constructor is private so no site can omit the national table again. The ALL literal-1 arm above shares this
operand model: its concatenation IS this rule (kb/Work PB1627).

**3.3e The computer paragraphs (kb/Work PB78, 2026-08-18).** `objectComputerParagraph : OBJECT_COMPUTER DOT
(({!objectComputerClauseAhead()}? computerName)? objectComputerClause* DOT)?` — ISO §2023:12.3.6.2's `[computer-name-1]`
is optional and the two clauses (`programCollatingSequenceClause | characterClassificationClause`) may follow the
period in any order (each at most once, §2023:5.2.6.4 — a duplicate is COBOL2104, the one choice-indicator reader, counted by the `ClauseCardinalities` row described under PB3133 below, not by the binder). Two load-bearing
decisions: (1) the X3.23-1985 clauses ISO 2002 deleted are MODELLED — `memorySizeClause` and `segmentLimitClause`
are `objectComputerClause` alternatives, `debuggingModeClause` follows SOURCE-COMPUTER's name or stands without it — and each is
gated at its own node (`VisitMemorySizeClause` / `VisitSegmentLimitClause` / `VisitDebuggingModeClause`, the last one
obsolete at 2002 and removed at 2014 — row `debugging-mode-removed-2014`, owner decision R61); both
paragraphs end in the `unrecognizedClause` error production (§3.10; kb/Work PB830 replaced the `~DOT` sink that
was there). (2) `characterClassificationClause :
{classificationAhead()}? CHARACTER? formatWord (…)` — CLASSIFICATION is not a token (a plain word at '85), so the
arm is predicated on the word itself, from the left edge; the clause BINDS since kb/Work PB64 T5 (A.4.9 item 7
claimed; it was parse-to-diagnose COBOL1518 until then — the LOCALE clause's shape), and its keywords
(CLASSIFICATION, and LOCALE / SYSTEM-DEFAULT / USER-DEFAULT in `localePhrase`) are `formatWord`s the §2023:8.9 funnel
never meets, while a locale-name-1 reference stays a `cobolWord` (kb/Work PB764). The name-less clause form is the 2002 relaxation of the '85 required-name
format (`computer-name-optional-2002`, `VisitObjectComputerParagraph`); `sourceComputerParagraph` is
`SOURCE_COMPUTER DOT ((computerName debuggingModeClause? | debuggingModeClause) unrecognizedClause?)? DOT?`. The
name-less WITH DEBUGGING MODE clause is the same 2002 relaxation (kb/Work PB5609): §1985:VI.4.3.2 nests the clause
inside the required name's bracket, §2002:12.2.4.1 (rendered, PDF p212 / folio 190) prints `[ computer-name-1 ] [ WITH
DEBUGGING MODE ]`, so `VisitSourceComputerParagraph` asks `computer-name-optional-2002` for a clause without a name,
and the clause's own row (`debugging-mode-removed-2014`) still makes it obsolete at 2002 and removed at 2014.
Both paragraphs share `computerName : cobolWord | {gatedWordFreeHere()}? reservedGatedWord` (kb/Work PB5804). A
computer-name is a system-name (§1985:VI.4.4.3 SR1), which §2023:8.3.2.1 SR1 bars only from being a reserved word, so a
reservation-gated word the targeted edition leaves free is a computer-name: the arm's match frees it for the token-level
gate (`ReservationGateRewriter`, §3.3a above), exactly as a definition slot's does. Without it the optional name let the parse leave the paragraph at a
word that heads a later edition's construct (`OBJECT-COMPUTER. CLASS-ID.` at 85 opened a class definition), and the gate's
second witness never saw the word. The predicate is left-edge and migration-blind: where the edition reserves the word the
slot is skipped for the construct it heads (`OBJECT-COMPUTER.` then `REPOSITORY.` at 2023). The one name check the
paragraphs make beyond the parse is 1985's: a computer-name spelled as one of this implementation's implementor-names
(a row of `ImplementorNameRegistry`, the one registry of every implementor-name the implementation specifies, assembled
from the SPECIAL-NAMES, ALPHABET code-name, ASSIGN device class and RECORD DELIMITER tables; kb/Work PB5884) is COBOL7624
below 2002 (§1985:IV.4.2.2.1.2's disjoint system-name sets; kb/Work PB5795), asked by
`VersionConformancePass.GateComputerName` from both paragraph visitors. The implementation specifies no language-name.

### 3.4 Delete dead grammars; quarantine JSON/XML (D5)

- **Delete** `Grammar/CobolDialect.g4`, `CobolParserGenerics.g4`, `CobolParserJsonXml.g4`,
  `CobolParserOO.g4`, `CobolPreprocessor.g4` (all unreferenced; two are stale duplicates of live code).
- **Move** `inlineMethodInvocationStatement` (the one live rule) from `Core/CobolExtensionsJsonXml.g4` into
  `Core/CobolOO.g4` (its true home — 2023 OO); it parses at every `--std`, carries its construct-id
  annotation at the `statement`-rule dispatch site, and is gated by the `VersionConformancePass`.
- **Delete** `jsonStatement` / `xmlStatement` from the fragment and the two `{is2014()}? jsonStatement` /
  `xmlStatement` arms from `CobolParserCore.g4:716-717`, plus the `jsonXmlExceptionPhrases` rule, and the
  `JSON`/`XML`/`PARSE`/`PROCESSING`-as-JSON handling. **Delete** the now-empty
  `Core/CobolExtensionsJsonXml.g4`.
- **Lexer tokens:** `JSON`/`XML` tokens: keep `PARSE`/`PROCESSING` (they remain context-sensitive user words
  per `cobolWord`), but remove `JSON`/`XML` keyword tokens if no ISO construct uses them (they become plain
  IDENTIFIERs — verify no lexer rule else-branch depends on them). The vendor JSON/XML→COBOL0313 disposition
  lives in `CobolErrorStrategy` as a token-keyed vendor hint — it is a parse-error re-diagnosis of
  hard-reserved tokens, not an ISO edition gate — so no recogniser is involved.

### 3.5 Generated-parser build (D7 + D8)

Behavior is already correct (portable flat-output regen, fail-hard, `.gitignored` `Generated/`,
java+pwsh prerequisites — `Invoke-Antlr4CSharp.ps1`, run by the csproj's `EnsureGeneratedFiles` target). Target
changes are hygiene:

1. **Package name → MSBuild property (DONE).** The generated namespace `WiseOwl.Cobol.Frontend.Parsing` is a csproj property
   (`AntlrNamespace`) passed to `Invoke-Antlr4CSharp.ps1` as `-PackageName`; this performed the D8 namespace rename with
   one property (the `using Core = CobolParserCore` aliases in consumers are a separate cleanup).
1a. **One up-to-date decision over every input (DONE, kb/Work PB2719, PB2730).** `EnsureGeneratedFiles` is the only
   staleness check: its `Inputs` are the `AntlrGrammar` item (`Grammar/**/*.g4`, an item because MSBuild never expands a
   wildcard in a target's `Inputs`), the generator script (which carries the tool flags), the `AntlrJar`, and a stamp
   (`obj/antlr-generation.stamp`, rewritten only when its text changes) carrying the namespace and the jar path. It
   runs the generator directly with `-PackageName`, `-JarPath` and `-OutputDir`, all mandatory and without defaults;
   the generator always generates, empties `Generated/` first and again on any failure (so a run ANTLR wrote before a
   warning cannot pass for up to date), and has no self-invocation guard. A warm tree therefore regenerates on a
   namespace, jar or flag change exactly as a fresh CI checkout does. `AntlrGenerationDriftTests` pins it.
2. **Delete the committed `.antlr/` caches** (`Grammar/.antlr/`, `Grammar/Core/.antlr/`) and add
   `**/.antlr/` to `.gitignore`. They are IDE build output; one caches a dead grammar.
3. **Narrow the SLL-bail catch** (`Frontend.cs:135`): `catch (Antlr4.Runtime.Misc.ParseCanceledException)`
   (thrown by `BailErrorStrategy`) plus `catch (RecognitionException)`. A `NullReferenceException` /
   `InvalidOperationException` from a buggy semantic predicate or lexer action now propagates as an internal
   compiler error (surfaced by the driver's top-level boundary — see DESIGN-driver.md) instead of being
   silently retried under LL.
3a. **The ANTLR runtime is our fork's build of 4.13.2 (kb/Work PB3504).** The tool jar is 4.13.2, and so is the C#
   runtime: `Antlr4.Runtime.Standard 4.13.2-wiseowl.1`, restored from the repo-local feed `nuget-feed/` (package source
   mapping in `nuget.config` sends that one package there), built from the fork WiseOwlSoftware/antlr4 = upstream
   `4.13.2` plus one fix. Upstream never published a 4.13.2 C# runtime, and 4.13.1 and 4.13.2 both carry the defect
   the fix removes: `PredictionMode.HasSLLConflictTerminatingPrediction` copied the predicated configurations WITHOUT
   a merge cache, so an SLL decision whose lookahead runs through nested calls re-merged its prediction contexts once
   per path and never finished (an EVALUATE operand with four nested FUNCTION calls; the Java reference runtime ran out
   of memory on the same ATN and tokens). This grammar meets the defect because its operand rules carry semantic
   predicates (`{boolExprAhead()}?`, `{boolArgAhead()}?`) and the first parse pass is SLL; the grammar was NOT
   reshaped to avoid it. `nuget-feed/README.md` records the provenance, the rebuild and the way back to an upstream
   release; `EvaluateNestedOperandPredictionTests` holds every later runtime pin to the fix by its allocation curve.
4. Keep the two-stage SLL→LL strategy verbatim (proven; the design does not touch the prediction pipeline).
   `ZeroTokenRewriter`'s ALGORITHM is likewise untouched — but see §7 for the one thing that changed underneath
   it: what counts as an arithmetic parenthesis (fix-queue PB48).

### 3.6 Preprocessor pipeline (namespace + one contract fix)

The preprocessor runs in this order (`Frontend.Normalize` then `Frontend.Preprocess`, `src/WiseOwl.Cobol.Frontend/
Pipeline/FrontendDriver.cs`):

```
PhysicalLines.Read (line entry: terminators, tabs, --nist archive markers — kb/Work PB1800) → NormalizeToFreeFormMapped (§2023:6.5, main source)
  → ConditionalCompilationProcessor.Manipulate, INTERLEAVED with CopyProcessor (§2023:7.2.1; library text normalized by
    the same §2023:6.5 walker — PB1067) → NistPreprocessor (if --nist) → DirectiveSiteProcessor → TurnDirectiveProcessor
  → PropagateDirectiveProcessor → RefModZeroLengthDirectiveProcessor → FlagDirectiveProcessor → COBOL-WORDS / LEAP-SECOND
```

Every stage after the COPY/conditional-compilation merge is line-count preserving (asserted). The three `{ ON | OFF }`
toggle stages (PROPAGATE, REF-MOD-ZERO-LENGTH, LEAP-SECOND) share ONE collection loop, `OnOffDirectiveStage.Collect`,
and ONE event type, `OnOffDirectiveEvent`, which the binder folds through ONE state, `OnOffDirectiveState`
(`IsOnAt`, `IsUnspecifiedAt`); each stage keeps only its keyword and its registry row (kb/Work PB2156, PB6668). Status of the target
changes:
1. **Namespace** `WiseOwl.Cobol.Frontend.Preprocessor` (D8) — done.
2. **One severity policy** (D4) — done: `ReferenceFormatDiagnostics` asks
   `EditionSeverityPolicy.For` and reads its rows from `ConstructRegistry`; no stage keeps a local `if (permissive)`.
   ⚠ Library text still gets NO `ReferenceFormatDiagnostics` (`CopyProcessor.NormalizeCopybookMapped` passes
   `diagnostics: null` — kb/Work PB1640), and the object is built per normalization call, so its once-per-compilation
   gates are once per FILE.
3. **Keep** the `TurnDirectiveProcessor` line-count-neutrality assertion (`Frontend.cs:103-105`, hazard H3) —
   it is a real safety invariant for TURN anchoring; convert the `throw` into a recorded internal diagnostic
   (consistent with the top-level exception boundary), not a raw exception.
4. The preprocessor remains hand-written (not the dead `CobolPreprocessor.g4`); that grammar is deleted (§3.4).

#### 3.6.0 Reference format — the ISO §2023:6.5 logical conversion is ONE pass (kb/Work PB1491, PB1493)

`LogicalLineConverter` (with its classifiers `FixedFormConverter` and `FreeFormConverter` and the one `LogicalLineBuilder` they feed; kb/Work PB2328) IS the §2023:6.5 logical conversion, for both
reference formats, and the only place source comments are recognized. Its model:

- **The initial format is a SELECTION, fixed by default** (kb/Work PB1362). §2023:7.3.24.3 GR2 "The default reference format
  of a compilation group is fixed form"; `InitialReferenceFormat` (`--source-format fixed|free|auto`,
  `CompilerDriver.Options.SourceFormat`, `Frontend.InitialFormat`) is the §2023:4.2.10 GR3 selection mechanism, and
  `IsFixedForm` runs only under `auto` — no detector can be the default, because the sequence area may hold any
  character (§2023:6.3.2) and text past margin R is legal, so every detector misreads some conforming fixed-form text.
  Library text starts in the format in effect for its COPY statement (§2023:7.3.24.3 GR3).
  **No test harness lets the detector choose** (kb/Work PB1757, PB6033; R57): a conformance-suite case states its format
  in its header, program text written inside a C# test is free form, stated (`tests/_shared/TestSourceFormat.cs`), a
  version-matrix row states `sourceFormat`, and a test of a fixed-form rule, a NIST program and the characterization
  corpus state fixed; `TestSourceFormatDriftTests` holds `auto` to the detector's own tests. (Measured 2026-09-30: the
  detector's past-column-72 veto had read 2,905 of the 3,576 goldens of the old corpus as free form.)
- **ONE line-entry stage: `PhysicalLines`** (`PhysicalLines.cs`, kb/Work PB1800 / PB1586 / PB1496 / PB1803) — the only
  place decoded source or library text becomes LINES, called once, at the entry of `NormalizeToFreeFormMapped` (main
  source and library text alike). It owns the four determinations ISO §2023:6.1 leaves to the implementor:
  **terminators** (DOC-A.1-156: LF, or CR LF; a CR not followed by LF is a character of the line — GnuCOBOL's
  `ppinput`; the lexer's line end is the LF only, so no stage ends a line at a lone CR); **tabs** (DOC-A.1-157: every
  TAB becomes the one to eight spaces up to the next tab stop — positions 1, 9, 17, … — everywhere, literals included,
  owner decision R55; the line keeps a `ColumnMap` from expanded index to physical CHARACTER POSITION ONLY when it held a
  tab or a supplementary-plane character, for the physical columns PB1801 and PB2983 need); **the `--nist` archive markers** (`*HEADER,` / `*END-OF,` become empty lines, only when
  `ccvsIndicators`, PB1803); and the line NUMBER (every `PhysicalLine` carries the file's own, so a SOURCE FORMAT segment
  needs no offset). Every consumer — `IsFixedForm` (the Auto detector), `FirstSourceDirectiveCandidate` / `DirectiveText`
  / `FormatSegments`, `FixedFormConverter.Convert` and `FreeFormConverter.Convert` — takes `ReadOnlySpan<PhysicalLine>` and never
  a string, so no caller can bypass the reader; `StripNistArchiveMarkers`, `ConvertFixedToFree`, the string
  `IsFixedForm` and the per-segment re-join are deleted. The free-form 255-position limit (§2023:6.1 SR3a; COBOL2653) is
  asked in the free-form arm (`FreeFormConverter.Convert`) on the expanded line — never on a fixed-form line, which may run past
  margin R (§2023:6.1 GR2b). Nothing after the stage has a tab or CR rule: the lexer's `WS` set is `[ \n]`, `TextWordScanner`
  and `SeparatorRule` agree, and `PhysicalLinesDriftTests` fails if a pipeline stage (the `WiseOwl.Cobol.Editions` assembly's `CompilerDirectiveLine` among them: a lone trailing CR on a directive line is an ordinary character as on a source line, owner 2026-10-31, kb/Work PB4310) spells `\t` or `\r`, if a
  reference-format walker splits text itself, or if `PhysicalLines.Read` gains a second production caller.
  ⚠ The stage's scope estimate ("five consumers, one slot") held; what the estimate missed is that the lexer and the
  text-word scanner each carried a private copy of the tab and CR rules (nine lexer sites, `TextWord`, `SeparatorRule`,
  three `TrimEnd('\r')` in later stages) — deleted in the same change.
- **The source map carries the column** (kb/Work PB1801, PB1688, PB1671): `MappedText` records a `LineOrigin` per
  resultant line — ordered `OriginSpan`s, each a physical line and the PHYSICAL column its stretch starts at — born
  where the reference format reads each physical line (`TextSite`: the program text's index in the expanded line and
  the line's `ColumnMap`, so a tab counts one column as in the editor, and a supplementary-plane character one, not
  two) and carried by `OriginWriter` through COPY,
  REPLACE and conditional compilation (`DESIGN-cc-in-copy.md` §3.5). A fixed-form diagnostic names the column the text
  was written in (positions 1–7 dropped by §2023:6.5 no longer shift it), a continuation fragment its own line and column,
  and a COPY / REPLACE diagnostic the column of the operand it is about. The reference-format gates' program-text
  columns go through the same `TextSite` (`Col`), so the two can never disagree. **One column unit** (kb/Work PB2983):
  a diagnostic's column is a CHARACTER POSITION of the physical line (§2023:6.1 GR1a, §2023:6.3.1), never a UTF-16 index. The
  parser reports a UTF-16 index of the resultant text, and the span structure is the conversion: a span runs one
  resultant unit per physical position, and `TextSite.Spans` ends a span at each tab and at each supplementary-plane
  character, so `LineOrigin.Locate` needs no knowledge of the text. The indicator-column gates (`FixedFormLine.IndicatorColumn`)
  need no site: a tab written in positions 1–7 fills through position 8, so an indicator that is not a space is
  always at position 7 (kb/Work PB2982). Text a later stage WRITES (a REPLACE replacement, COPY ... REPLACING text) gets the same conversion from `OriginWriter.Append`, which ends its span at each supplementary-plane character exactly as `TextSite.Spans` does, so a column the parser reports inside written text is a character position too (kb/Work PB3031; `CharacterPositions` lives in `Common` beside the writer, not in the preprocessor).
- **The format is STATE of an in-order walk** (`FormatSegments`, kb/Work PB1361): each line is asked whether it is a
  directive in the program-text area of the format in effect (`DirectiveText` — positions 8 to margin R of a source
  line in fixed form, the whole line in free form; §2023:7.3.3 SR2/SR3), `>>SOURCE` and a format-changing `>>POP` update the
  state, and a SOURCE FORMAT directive on the first line may be in either format (§2023:7.3.24.3 GR4).
  `CompilerDirectiveLine.TryParse` has ONE reading — only spaces before `>>` — shared with every later stage.

- **ONE `LogicalLineBuilder` both formats feed** (kb/Work PB1804, PB1359, PB1492): the resultant compilation group is a
  list of lines with a parallel origin list (kb/Work PB82) — one resultant line per physical line, except a continuation
  line, which occupies none — together with the LATEST LOGICAL line and the literal state that line ends in
  (`LiteralState`: the opening quotation symbol, the literal kind, the form of continuation used so far, and whether
  the line ended in a floating indicator). Each reference format supplies only a per-line classifier:
  `FixedFormConverter` reads the indicator area and the program-text area (positions 8–72, space-filled), the free
  converter takes the whole line. The builder's operations are the §2023:6.5 rules: a blank or comment line is logically
  discarded (§2023:6.5 GR2) — it keeps its slot as an EMPTY line, is never the join target and never touches the literal state
  (§2023:6.3.5 / §2023:6.4.2 "Comment lines and blank lines may be interspersed among lines containing the parts of a literal");
  a source line is a new logical line (§2023:6.5 5), 7)); a fixed continuation line (hyphen in column 7) joins the latest
  logical line (§2023:6.5 GR6); and **the line after one that ended in a floating literal continuation indicator** — a
  quotation symbol followed by a hyphen, ending the line inside a literal — is the continuation line of §2023:6.5 GR8, in
  EITHER format (§2023:6.5 GR4 cuts the continued line before the indicator, §2023:6.5 GR8 appends the continuation line's content
  after its opening quotation symbol). Writing the join against "the last line written" is what made an interspersed
  comment line receive the continuation and a blank line crash the origin tracking.
  The continuation RULES are checks of this state, written once for both formats: the first nonblank character of a
  continuation line is the literal's opening quotation symbol (§2023:6.2.3.2 SR6; COBOL2684), a national literal is
  continued only by the floating form (§2023:6.3.5 SR2; 2685), a floating indicator never stands on a fixed-continuation
  line (SR5; 2686), a literal is continued by one form only (SR4; 2687), a join never spells `==` or `::` (§2023:6.3.5 SR2; 2688,
  and `*>` / `>>` keep 2496), no inline comment follows the indicator (§2023:6.3.7.3 / §2023:6.4.4.3; 2689), and a free-form
  line of a continued literal holds literal content (§2023:6.4.2; 2690). §2023:6.2.3.2 SR4's first sentence — the floating
  indicator only for an alphanumeric, boolean or national literal — has no violation to detect: the indicator is
  recognized only inside a literal, and every quotation symbol opens one of those three kinds. The one literal-aware
  scan also finds a compiler directive written after program text (§2023:7.3.3 SR2; 2691), so a rule broken in a copybook
  or in free form is found where it is broken. Pseudo-text continues by these rules for free (§2023:7.2.3.3 SR8, §2023:7.2.4.3 SR8):
  the join precedes text manipulation.
- **The join target is the LATEST LOGICAL line** (§2023:6.5 6) a)/b) "appended immediately to the right of the last
  character in the latest logical line of the resultant compilation group"), tracked by index. **A compiler directive
  line is never a join target** (§2023:7.3.3 SR1 "specified on one line", kb/Work PB1360): the builder records whether the
  latest logical line is a directive line (`_latestIsDirective`, set where the line is emitted by the SAME
  `CompilerDirectiveLine.TryParse` + `CompilerDirectiveCatalog.IsDirective` recognition every directive stage uses), and
  a fixed-form hyphen line or the line after a floating literal continuation indicator that follows one is
  COBOL2696 and takes a discarded slot instead of extending the directive's operand — in both formats, IF and
  EVALUATE lines included (§2023:7.3.16.3 SR1, §2023:7.3.13.3 SR2 each put the operand entirely on its line).
- **The indicator area holds a §2023:6.2.2 fixed indicator or it is diagnosed** (kb/Work PB1494): `*` `/` `-` space, and
  COBOL-85's debugging `D`; anything else is COBOL2616 and the line is read as source. The NIST CCVS column-7
  conventions (S/Y debugging, P/J/H/E/U/B excluded alternates — B being the switches-not-implemented half of the
  A/B switch-status pair, kb/Work PB3347 — any other letter a primary-configuration line) are a
  DIALECT — `ccvsIndicators`, on only under `--nist` (`FixedFormConverter.KindOf`). The obsolete comment-entry reading
  of AUTHOR … REMARKS applies only inside an IDENTIFICATION DIVISION (`_inIdentificationDivision`).
  The edition-scoped questions are decided by LATER stages and the registry, not by this pass (kb/Work PB1802, owner
  decision kb/Work R61): a comment-entry paragraph (AUTHOR … SECURITY, REMARKS) keeps its HEADER as program text — the
  header line is written `AUTHOR. .`, the paragraph's terminating period standing for the discarded comment-entry,
  because COBOL-85 ended the entry at the next Area-A word — and only the entry (the rest of the header line and its
  Area-B body) is discarded, at every edition, so the `identification-comments-removed-2002` gate (COBOL0902 from
  2002) and the `remarks-removed-85` gate (COBOL0902 at every edition, kb/Work PB5026) see the same paragraph in either
  format. The FREE-form classifier (`FreeFormConverter`)
  does the same (docs/CONFORMANCE.md D-CE1, kb/Work PB3245 review R1-1): a line whose first word is a comment-entry
  paragraph's word is written `AUTHOR. .` and the rest of that line, the entry, is discarded (GnuCOBOL 3.2's `-free`
  reading; no edition has both free form and a comment-entry), so in neither format does comment-entry text reach the
  lexer, where an apostrophe in a name would be an unclosed literal (COBOL5563) and a comma with no space after it a
  misplaced separator. The comment-entry exists
  only in an IDENTIFICATION DIVISION, so library text is converted starting in the division its COPY statement stands in
  (`DivisionCursor` reads it off the text-words before the COPY; `CopyProcessor` hands it to the shared walker, and the
  state is carried across a text's SOURCE FORMAT segments in either format, `ConvertSegment`) — a `REMARKS.` paragraph
  copied into a PROCEDURE DIVISION is program text. `DivisionCursor` is the ONE rule for which division a text is in
  (kb/Work PB2739, PB4241), fed by the fixed-form and free-form converters over the LOGICAL lines they have settled
  (`LogicalLineBuilder.ReadInto`, asked where a new TEXT line is about to be classified — a blank or comment line is discarded and joins nothing, so it asks nothing — so a header continued onto a
  second line, `PROCEDURE DIVI` / `-SION.`, is one word) and by the COPY driver over logical text: a `DIVISION` word
  preceded by `IDENTIFICATION` / `ID` enters, any other `… DIVISION` leaves, and `PROGRAM-ID` / `CLASS-ID` /
  `FUNCTION-ID` / `INTERFACE-ID` / `METHOD-ID` enter (the header being optional, §2023:11.2.1) — wherever the word begins in
  the program-text area (§2023:6.3.1 draws no Area A line), a word merely ending in `-ID` being a user's name; within the
  conversion only the comment-entry paragraph's start and end are Area-A facts (the COBOL-85 placement rules are asked
  after the parse, below). A COPY or REPLACE statement is not text that stands in a division: the cursor passes over it
  from its COPY / REPLACE word to its separator period outside pseudo-text, across lines, so a `REPLACING ==PROCEDURE
  DIVISION== BY …` operand moves nothing. §2023:6.5 converts BEFORE conditional compilation, COPY, REPLACE and the
  `>>COBOL-WORDS` stage, so the converter reads the words as written and the division is a THREE-VALUED fact
  (`DivisionCursor.InIdentificationDivision`: yes, no or NOT KNOWN; docs/CONFORMANCE.md D-CE2, kb/Work PB4281). It is not
  known after a `>>IF` / `>>EVALUATE` group whose branches do not all end in the same division (the one no condition selects
  included, absent an `>>ELSE` / `>>WHEN OTHER`), after a `>>COBOL-WORDS` directive that names a word the cursor reads (it may be
  respelled; a directive naming none changes nothing the cursor reads) and after a REPLACE / `COPY … REPLACING` that names a word the cursor reads. A paragraph word at the head of an
  Area-A line (or of a free-form line) in a CERTAIN identification division is discarded now (`AUTHOR. .`), in a certain
  other division is program text, and where the division is not known it is CARRIED: each physical line of the candidate
  (header and entry) becomes an inert comment-like slot of the logical text (`CommentEntryCarrier`,
  `LogicalLineBuilder.AddCarrier`; the `TextCarrier.CommentEntry` kind of the one carrier catalogue, `TextCarrier`, beside `TextCarrier.DebugLine`; kb/Work PB6443) holding the physical line, and
  `CommentEntryResolver` — placed in `Frontend.Preprocess` after the merged driver and the COBOL-WORDS stage, before the
  lexer; `CommentEntryResolutionOrderDriftTests` keeps the place — decides it on the finished text with a cursor that reads
  the words through the group's `CobolWordsMap`, writing the identification case as `AUTHOR. .` and NAMING the
  program-text case: a candidate that is program text was hidden from the stages that must read it (its COPY and REPLACE
  statements, the replacing over its words, its directives), so `Frontend.RunTextStages` runs the normalizer and
  `Preprocess` again with that candidate's physical line pinned as program text (`CommentEntryPins`, read by the two
  converters where the division is not known) until a run names none. A run pins ONE candidate, the EARLIEST of the
  finished text that is program text (kb/Work PB4487): reading it changes only the text after it, so it is settled,
  while the candidates after it were decided with it hidden (its COPY may bring in the IDENTIFICATION DIVISION a later one
  stands in) and are decided again by the next run. A pin names the candidate's line in its INCLUSION
  (`CommentEntryPin`: file, inclusion, line; the source text is inclusion 0 and the COPY driver numbers each library text
  it normalizes 1, 2, … in text order, the number travelling in the carrier), so a library text two COPY statements bring
  in is decided per inclusion. The COPY driver's
  cursor reads the text the conditional-compilation stage has already cut and hands a COPY's library text the division it
  finds, or NOT KNOWN. The cursor belongs to a TEXT, not to a block the
  merged driver flushes between directive lines; a spliced library
  text hands its end division back to the text it was spliced into. And the `D` indicator is
  gated by the registry row `debugging-line-removed-2014` (accepted at 85, obsolete at 2002 — COBOL0903 — removed at
  2014 — COBOL0902; the NIST S / Y letters are the CCVS dialect, never gated, and excluded as comment lines). The 2002
  FLOATING spelling `>>D`, in either reference format, is the same line in a second spelling (kb/Work PB4298): both
  classifiers call `LogicalLineBuilder.TryEmitFloatingDebugging`, its own row `floating-debugging-indicator-2002` gates
  it (introduced 2002, obsolete 2002, removed 2014), and SR8 (it on a fixed `D` or `-` line) is COBOL5770. A `D`
  line is NOT decided here (kb/Work PB1705, owner decision R56): the clause that makes it source is further down the text
  than the line, so the converter CARRIES it — `TextCarrier.DebugLine.Text` + its program text — and the
  lexer reads the carrier as the hidden `DEBUG_LINE` marker and the text as ordinary tokens. The builder reads the line
  like any source line (`LogicalLineBuilder.EmitDebugging`: the literal state it ends in is tracked, a blank one is a
  blank line, kb/Work PB1914) and, so that both readings agree on every other line, a `D` line written while the latest
  logical line is inside a literal that needs its continuation is passed over like a comment — the continuation line
  after it continues the literal (§2023:6.3.5 SR2) — and keeps a logical line of its own after the joined one, NOTED to the
  per-compilation `ReferenceFormatDiagnostics` (docs/CONFORMANCE.md D-DEBUG; kb/Work PB2490: `Rewrite` also names the
  lines it keeps as source, `Frontend.Parse` hands their origins back to the diagnostics, and a noted line that is
  source stands between the parts of a literal where only comment and blank lines may — COBOL3473);
  `Parsing/DebuggingLineRewriter` (first in `Frontend.LexAndParse`) keeps those tokens when the line's source unit, or a
  unit containing it (§2023:12.3.5.4 GR1), declares SOURCE-COMPUTER … WITH DEBUGGING MODE and moves them to the
  `ABSENT_DEBUG_LINE` channel otherwise, so the parser, `SeparatorRule` and `PictureSeparatorPeriodRule` never read an
  absent line. It reads the unit nesting (PROGRAM-ID … END PROGRAM) and the clause off the TOKENS, so a change to the
  `sourceComputerParagraph` / `debuggingModeClause` rules is a change to its `DeclaresMode`. A debugging line inside an open
  PICTURE clause or subscript region is the one shape it cannot settle on tokens (kb/Work PB1913): which of "source" and
  "comment" the line's text is decides whether the text moves the LEXER's own mode (a `)` that closes the subscript,
  the picture string that ends PICMODE). PICMODE and SUBSCRIPT therefore skip the line's text and leave a
  `DEBUG_LINE_IN_REGION` marker (`PIC_DEBUG_LINE` / `SUB_DEBUG_LINE`); `Rewrite` returns the FIRST such line whose unit
  declares the mode, `Frontend.LexAndParse` blanks that line's carrier (`WithCarriersBlanked`: same columns, same
  offsets) and lexes the text again, and the loop ends when no region line is source. Only the first per pass,
  because the tokens after a skipped source line were lexed without its text; the tokens up to and including it are
  exact, and a region sits after the unit's SOURCE-COMPUTER paragraph. The fragment re-parses
  (`FragmentParse`, `ReparseArgs`) read a slice of THAT text, in which every carrier left is a comment line, so
  `HideAll` is exactly right for them.
  §1985:VI.7.3 asks the program to be syntactically correct "with or without" its debugging lines as comments, at `--std 85`
  only (kb/Work PB5212, PB5990): `Frontend.ReportDebuggingLinesBreakingTheProgram` (the lines that are source, parsed again
  hidden: COBOL7061) and `ReportDebuggingLinesBreakingTheProgramAsSource` (the lines that are comment, `Rewrite`'s
  `hiddenLines`, parsed again with their carriers blanked: also COBOL7061) are the two directions; each runs after a clean parse. The as-source reading runs the same token screens source text gets (`Frontend.ReportTokenScreens`: lexer errors, the unterminated-literal screen, the PICTURE separator period and the separator rules) beside the parse, and a hidden line COBOL7060 already refused is left a comment there, so one cause draws one code.
- **The program-text area is always positions 8–72**, a shorter record read as space-filled to margin R
  (DOC-A.1-157), so a continued literal carries every position to margin R (§2023:6.3.5).
- **A syntax error beside text the margin cut NAMES the cut** (kb/Work PB2555; COBOL5788). Text past margin R is not program
  text (§2023:6.3.1; Annex A.1 item 158), so the reference format drops it; a statement that ran past the margin then ends early and
  the parse fails at the NEXT token, or at a word the margin cut in two (`END-SEND` written across position 72 reaches the
  parser as `END-SEN`). The reference format RECORDS the cut and the syntax-error listener ASKS, the same split as the areas
  below: `ReferenceFormatMap.CutAt(line)` holds, per fixed-form physical line, the text past margin R (`MarginRCut`, in
  `Frontend.Common`), and `FixedFormAreas.MarginRCutAt` composes it with the resultant-line map, so the listener
  (`CobolErrorListener.NoteMarginRCut`, behind `IMarginRCutLocator`, which keeps `Parsing` off `Preprocessor`) asks about a
  token's position. The warning is reported BESIDE the error (the cause first, PB4131), once per cut, in three shapes: the
  OFFENDING token ends at margin R with the cut text right behind it (the word was cut), the token BEFORE the offending one
  is the last of a cut line and the offending token stands on a later line (the statement ended early), or a line BETWEEN
  those two tokens holds text only past margin R (PB4372: its program-text area is blank, so it reads as blank, no token of it
  anchors a question, and the listener asks of every resultant line between the tokens that holds no program text
  (`MarginRCut.HoldsProgramText` false; the message names a line that "has no program text"). A tokenless line that DOES hold
  program text was consumed by a stage after the reference format (a directive, a COPY statement) and is never asked about; nor
  is a line the compiler never READ, which holds no program text either (PB4412): a line a TEXT stage omitted (a false `>>IF`
  or unmatched `>>WHEN` branch, ISO §2023:7.3.16.4 GR3, §2023:7.3.13.4 4) and 5)) is born-marked in its `LineOrigin` (`LineOrigin.Omitted`,
  `AsOmitted()` at the stage that drops it; every later stage carries the origin, `SourceLineMap.IsOmitted`) and
  `FixedFormAreas.MarginRCutAt` answers null for it, so the next kind of text-stage omission is one `AsOmitted()` call; a
  debugging line without debugging mode is a comment line, decided by `DebuggingLineRewriter` on the TOKENS after the line map
  exists, so it is read back from the token stream (`DebuggingLineRewriter.Hide` moves the marker too, and `AbsentLines` names
  the lines between two tokens — a blank debugging line is carried as the bare carrier for exactly that reason, so the rewriter
  sees it; WITH DEBUGGING MODE leaves the line source and asked about)). It is never reported
  for a line with no cut: text past margin R that is blank, the rest of an inline comment (§2023:6.3.7.3), a comment line, a
  numeric sequence area (`MarginRCut.IsSequenceNumber`), or the identification tags (`FitsIdentificationArea`: one word of at
  most eight characters, positions 73–80, the COBOL-85 card-image convention) of a file in which such a word recurs on at
  least `MarginRCut.RecurrenceThatMakesATag` (two) lines, a tagged blank line counting. Shape cannot tell ONE tag from the
  one-word tail of a statement, so a lone tag-shaped word still draws the note, which says "may". The note is asked only by a
  parse error; the program that still parses is the other arm (kb/Work PB4999, COBOL6688): `MarginRCutScreen.Warnings`
  asks the SAME locator, after the parse, of every default-channel token of the stream, and a token whose last character
  stands at position 72 with the cut text right behind it (`LocatedMarginRCut.EndsAtMarginR`, the decision the listener's
  in-word arm already used) draws the warning, because the format read the token short and the program means something else
  (`Y ** 0.7` with the `7` at position 73 is `Y ** 0.`). A cut set off by a space (a sequence number, a tag) is no cut of a
  token and stays silent, as does every shape `CutAt` answers null for; a line that already drew COBOL5788 is not named twice;
  an omitted or absent debugging line has no default-channel token. The text of the two warnings is `MarginRCut.Account` and
  `MarginRCut.Remedy`, one sentence for both.
  `MarginRCut` carries the margin twice because the two units differ on a line holding a tab (kb/Work PB4373): `Column` is the
  physical column the file holds the cut at (what the warning's location names), `LastProgramTextPosition` is the position the
  format fixes (72, `FixedFormLine.MarginR`) and the one the message states, so the positions it quotes for the cut text
  (`FirstCutPosition`, `LastCutPosition`, counted in characters, `CharacterPositions`) continue from it; a line whose two
  differ says so in the message, in both of its forms (a line with program text, and one with none).
- **COBOL-85's areas A and B are a fact the reference format RECORDS and a pass after the parse ASKS** (kb/Work PB3147;
  VCR Table 7 row 7.35). ANSI X3.23-1985 split the program-text area into area A (positions 8–11) and area B (12 to
  margin R) and placed every item by where it begins its line; ISO/IEC 1989:2002 removed the split (§2023:6.3.1, §2023:6.3.5), so
  the two rules — an area-A item (a division, section or paragraph header, a level indicator, level-number 01 or 77,
  DECLARATIVES, END DECLARATIVES, an end marker) STARTS in area A (`fixed-form-area-a-item-outside-area-a-2002`,
  COBOL3734; §1985:IV.7.3.3 "starts in area A of any line", so `X. Y.` with Y in position 11 is legal and Y in position 12 is not: kb/Work PB5497), and any other text that begins a line, a level-number other than 01 or 77 excepted, begins in area B
  (`fixed-form-text-in-area-a-2002`, COBOL3735) — are asked at `--std 85` only. Neither half can be asked alone: which
  token heads an item is the grammar's, where a token begins is the reference format's. So `FixedFormLine` is the ONE
  definition of the area (`AreaAWidth`, `ProgramTextStart`, `BeginsInAreaA`; the comment-entry reader uses
  it too), `ReferenceFormatMap` answers, per fixed-form physical column (tabs expanded), its area
  (`AreaAt`: area A, area B, or no area — free form), `FixedFormAreas` composes the converged pass's `SourceLineMap` with
  every text's map so a TOKEN's area is that of the place it was LAID OUT at (through COPY, REPLACE and tabs alike;
  `Frontend.Areas` → `EditionContext.Areas`), while WHETHER it begins its line is a fact of the RESULTANT program, read by
  the pass from the token stream (no token before it on its resultant line), because the program is judged only after
  all COPY and REPLACE processing (§1985:XII.2.4 GR8; kb/Work PB5313). The laid-out place is the token's origin except for
  the words of a pseudo-text-2 a replacement places: they stand at the text they replace (the origin diagnostics name)
  but are laid out where pseudo-text-2 wrote them (`OriginSpan.Layout`, written by `OriginWriter.AppendLaidOut`), since
  each "begins in the same area of the resultant program as it appears in pseudo-text-2" (§1985:XII.2.4 GR9); REPLACE's
  pseudo-text-2 is laid out the same way (the determination for §1985:XII.3.4 GR10, whose sentence COPY's GR10 carries
  beside that rule), and identifier-2, literal-2 and word-2 keep the replaced word's area. A new stage that places text
  written elsewhere lays it out with the same call, and the pass needs no change. `Validation/AreaPlacementPass`
  (pre-bind, beside `LevelNumberPass`, so its diagnostics join the edition gates' instead of pre-empting them as a
  front-end error would) collects the heads from the tree — rule-owned items by their context's first token, the
  headers a rule writes INLINE (`X DIVISION`, `METHOD-ID.`, `END METHOD`, `END DECLARATIVES`) by their spelling among a
  rule's children — and asks every token once. A token that heads nothing is screened by the area-B arm automatically,
  so a new statement, clause or entry needs no change; a new kind of HEADER is one line in the pass. Rejected: a parse
  predicate for the area RULE (PB2720 removed the last one; the rule is an edition's, not the grammar's) and a front-end
  check (a FrontendError would hide every bind-time edition gate of the same program).
  **The parse READS the same fact for the separator period** (kb/Work PB6011). "The last clause is always terminated by a
  separator period" (§1985:IV.7.4), and an entry continued on a later line goes on in area B (§1985:IV.7.3.3), so an integer
  that begins its fixed-form line in area A inside the data division can only be the next entry's level-number. Without
  that fact `01 A PIC X VALUE "A"` then `01 B PIC X.` parsed as one entry whose VALUE list took `01` and `B`, and the user
  got COBOL3735 at the 01 and four cascades. `FixedFormAreas.LineOpeningsInAreaA` (the one reading of "begins its line",
  `LastLineOf`, shared with the pass) lists the tokens of the stream that begin their line in area A, at an edition without
  the `fixed-form-text-in-area-a-2002` row only; `Frontend.NewParser`, the one place a whole-group parser is made, hands it
  to `CobolParserCoreBase.AreaAOpenings` for every parse of every stream (a debugging line read as source has its own). The
  token stream carries the period instead (kb/Work PB6811): `MissingPeriodStream.InsertInto`, run by `NewParser` over the
  filled stream before any parse, puts ONE virtual separator period (a `DOT` of the opening's line and column with an empty
  span, `MissingPeriodStream.IsVirtual`) before every area-A opening whose previous program-text token is no period, so the
  entry or sentence ends there by the grammar's own rule, and `CobolParserCoreBase.MissingPeriods` counts them into
  `NumberOfSyntaxErrors`. The report is the one COBOL0307 sentence (`MissingPeriodStream.Violations`, built by the one
  `ParseErrorDiagnoses.BuildMessage`, "missing token before" the opening, since the period is the missing token) at the
  opening, placed among the parse's reports by position. A foreign run the virtual period ends (the error production's
  node whose last token precedes it: `01 W-X PIC X FOO` then `05 W-Y`) is refused by name before it, in a report of its
  own (`ClosedFormats.RefusalOf`, the refusal `ClosedFormatPass` makes, which a unit with the missing period never reaches;
  kb/Work PB4301), as the parse layer does at an edition without areas. A fault AT a virtual
  period is the missing period itself, so `CobolErrorListener` hears none (a construct that wanted an operand there meets
  the period instead). Two arms, one per division, each told from the tokens (the division is read off its header words:
  `PROCEDURE DIVISION` opens the procedure division's body at the separator period that ends the header, `DATA DIVISION`
  opens the data division, any other division header or `END PROGRAM` closes both): in the DATA division an INTEGERLIT
  (the next entry's level-number); in a procedure-division SENTENCE (every token whose previous program-text token is no
  period, a sentence ending only at a period) a token of `procedureName`'s first set (`ParserGrammarFacts.IsProcedureNameToken`:
  an integer, a user-defined word, a context-sensitive word, a reservation-gated word) that a period or SECTION follows. This
  replaces the left-edge predicate `{!nextEntryOpensHere()}?` the grammar asked at every operand position (PB6011/PB6018),
  whose cost was the third of the cold parse CPU measured by PB6811; `AreaAOpeningDriftTests` pins that no grammar rule asks
  the area again and that the stream pass reaches every operand token. The rule does not decide legality (every source it
  changes is refused by COBOL3735 or the missing period either way); it decides which refusal is reported. From COBOL-2002 on
  there are no areas (§2023:6.3.1) and free form never had them (§2023:6.4.1): the set is empty, nothing is inserted, the
  parse is the earlier one, and the same source keeps the operand reading and its cascades, which no layout fact can settle there.
  **The procedure division's twin** (kb/Work PB6018): "The paragraph header or paragraph-name starts in area A"
  (§1985:IV.7.3.3), "the section header must start in area A" (§1985:IV.7.3.2), and a sentence is continued "by starting
  subsequent line(s) in area B" (§1985:IV.7.2.2), so inside a SENTENCE a token that begins its line in area A and writes a
  header (the separator period or SECTION follows it) is the next paragraph's or section's name: the second arm above. So
  `MOVE "B" TO A` then `P1.` ends the MOVE at the virtual period before P1, and the recovery reads the same fact where a
  fault stands at an area-A token the stream did not name (`OffendingPosition.OpensTheNextEntry`, `CobolParserCoreBase.OpensTheNextEntry`):
  hint 14 reports the period missing at the header whatever state the statement was left in, and the kind-refusal (0i) and
  the ended-statement diagnosis yield to it. The decision for an operand the source wrote in area A followed by a period
  (`MOVE "B" TO` then `A.`): the reference format's reading wins, the word is a header and the report is the missing period
  at it (COBOL3735 "begins in area A" stays the report for every area-A operand that writes no header). From COBOL-2002 on the
  set is empty and the parse and its diagnostics are unchanged.
  **The one half the pass cannot ask is the CONTINUATION line** (kb/Work PB3168): X3.23-1985 also requires "Area A of a
  continuation line must be blank" (§1985:IV.7.2.2; VCR row 7.35), the same
  `fixed-form-text-in-area-a-2002` row. A continued literal's tail is no token's start, and a resultant position has no
  inverse to the physical line, so only the §2023:6.5 logical conversion — which alone sees the hyphen — can name the line:
  `LogicalLineBuilder.Add` asks `FixedFormLine.IsAreaAOffset` of the first character of every fixed continuation line and
  reports through `ReferenceFormatDiagnostics.OnContinuationTextInAreaA` (every such line, the first text's column), the
  way the other §2023:6.3.5 continuation rules are reported. It is therefore a front-end error: the one place this family does
  hide the bind-time gates, accepted because the line is the only fact the rule has and a continuation line in area A is
  rare. The same fact makes a continuation line holding a period or a word in area A one diagnostic, not two: the row is
  not yet introduced at every edition the pass screens, so the report is an error on both axes, the compilation returns
  `FrontendError` before the bind, and the area pass never sees that token (it needs no exemption). A comment-entry
  paragraph's continuation lines are commentary (discarded before the builder) and are not asked.
- **A column is a CHARACTER POSITION — one code point — and never a string index** (DOC-A.1-157, kb/Work PB1966): a
  supplementary-plane character is two UTF-16 units and one position. `CharacterPositions` (count, index of a position,
  position of an index) is the one definition, `FixedFormLine` the one reader of a fixed-form line's columns (sequence
  area, indicator, program-text area, margin R), `PhysicalLines` expands tabs by position, and the builder's diagnostic
  columns are positions; `PhysicalLinesDriftTests.NoPipelineStage_ReadsAColumnAsAStringIndex` refuses a column read as
  `line[6]`, `line[7..72]` or `line.Length > 72`.
- **ONE literal-aware scan** (`ScanProgramText`) serves every line kind, with the literal state CARRIED IN — so §2023:6.5
  3) removes an inline comment on a continuation line too, a quotation symbol ends a literal only when it is the one
  that opened it, and it stops at the floating literal continuation indicator and at a directive after program text.
  It replaced two scanners that disagreed (a comment strip that assumed "not in a literal" and a
  state scan that treated either quotation symbol as closing). What a literal's delimiters are and what a comment
  indicator is, it asks `CobolSourceText` (WiseOwl.Cobol.Editions, beside `CobolSpace`; kb/Work PB2621): the §2023:8.3.5 SR5
  opening delimiters with their B/N/X/BX/NX prefixes, the closing delimiter with the §2023:8.3.3.2.3 SR3 doubled quotation
  symbol as content, and the §2023:6.2.3.1 comment indicator `*>`. The text-word scanner and the directive-line parse ask the
  same reader, so the scan keeps only what is its own: the literal state carried ACROSS a line end (a quotation symbol
  that ends a line may be the first half of a doubled one), the floating continuation indicator and the directive after
  program text. `LiteralScanDriftTests` refuses a text stage that spells the comment indicator, the quotation-symbol
  pair or a doubled-quotation test again.
- **Comments never leave this pass.** A comment line becomes an empty line and an inline comment is cut, in fixed
  AND free form, so no later stage (the lexer's picture mode, the COPY/REPLACE text-word scanner, the NIST
  substitutions) has a comment rule to get wrong. The lexer keeps `COMMENT_START` (and `PIC_COMMENT` /
  `SUB_COMMENT` in its other modes) only for the INTERNAL `*>` carriers written after this pass: the COPY stage's
  not-found notes. The debugging-line carrier is read as the `DEBUG_LINE` marker (kb/Work PB1705) — and inside a
  PICTURE or subscript region as `DEBUG_LINE_IN_REGION`, which the frontend turns into plain source or leaves a
  skipped comment (kb/Work PB1913).
- **The reference-format diagnostics live in ONE per-COMPILATION object** (kb/Work PB1640): `ReferenceFormatDiagnostics`
  (edition, strictness, the bag), created once per front-end pass and shared by the main source and EVERY copybook —
  library text is read by the same §2023:6.5 walker (§2023:6.5 applies to "lines of source text and library text"), so a rule
  broken in a copybook is reported at the copybook's file and line, and a once-per-compilation gate fires once, not
  once per file (the file is an argument of each report, never state of the instance). It holds the edition gates —
  `floating-comment-indicator-2002` and `floating-literal-continuation-2002` (COBOL0900, once per compilation, asked
  in FIXED form only: free form is itself a 2002 introduction reached below 2002 only through the `--source-format
  free|auto` selection, and its comment and its literal continuation are the floating ones; **the comment indicator's
  gate is asked of the FINISHED text, not of the conversion** (kb/Work PB5470): COBOL-85 has no floating comment, `*>` is
  an ordinary text-word there (§1985:III), so the fixed-form conversion below 2002 leaves it in the text
  (`ReferenceFormatDiagnostics.FixedFormReadsFloatingComments`, the one edition predicate), COPY and REPLACE read it in
  library text and pseudo-text, and `SurvivingFloatingComments`, run in `Frontend.Preprocess` after the comment-entry
  resolver, NOTES each one that survives, and `Frontend.Parse` refuses it (COBOL0900 and, after a character, COBOL2495)
  once the lexer's debugging comment treatment has said which text is program text: a debugging section's and a debugging
  line's text is compiled as comment lines without WITH DEBUGGING MODE (§1985:XV.2.1.3 GR2, §1985:VI.4.3.4 GR5) and a
  comment line holds any character, so `DebuggingLineRewriter.Rewrite` reports the text lines it makes comment and
  `ReferenceFormatDiagnostics.ReportSurvivingFloatingComments` skips them (kb/Work PB5588); the compiler's own note for a
  COPY that brought in no text is `*>` + U+FDD2, `TextCarrier.CopyNote`, which no text reader takes for source),
  `debugging-line-removed-2014`,
  `floating-debugging-indicator-2002`, `col7-continuation-obsolete-2023` and `fixed-form-word-continuation-removed-2023` — and the syntax-rule diagnostics
  above, plus SR2 (a `*>` not preceded by a separator space — COBOL2495; the text after it is still the comment) and
  SR3 (a continuation line completing a `*>` or `>>` begun at the end of the line it continues — COBOL2496).

#### 3.6.1 Directive state — `>>PUSH` / `>>POP` (kb/Work PB941)

ISO §2023:7.3.22.4 GR2 makes PUSH/POP a rule about a SET — "the state of all of the directives other than EVALUATE, IF,
PAGE, POP, or PUSH" — while the state itself lives where each directive is processed: the reference format in the
normalizer, the compilation variables and the frontend-inline FLAG options in the conditional-compilation driver,
the line-scoped toggles (TURN, REF-MOD-ZERO-LENGTH, FLAG-02/14) and the group-prefix values (COBOL-WORDS,
LEAP-SECOND) in the post-COPY stages. The design is therefore ONE mechanism with carriers, never per-directive save
code:

* **`DirectiveStateStack`** (Frontend/Preprocessor) — the PUSH/POP pairing: a stack PER pushable directive row,
  `PUSH ALL` fanning out to `CompilerDirectiveCatalog.PushableRows` (DERIVED from the PUSH row's
  `excludedDirectives`, so a new directive row is pushed by existing), a POP removing the most recent save, and
  `Apply` answering §2023:7.3.20.4 GR2's "unsuccessful". Each state-holding stage runs its own instance over the same
  PUSH/POP sequence and registers an `IDirectiveStateCarrier` for the rows it holds; every instance keeps a stack
  for every row, so the pairing is identical in every stage.
* **Where the ops come from.** The normalizer and the conditional-compilation driver meet PUSH/POP lines in
  encounter order and `Apply` them directly (the driver only in an emitting branch). `DirectiveSiteProcessor`
  records the ops of the FINAL text, blanks the lines, and issues the one COBOL2297 warning; every later stage
  REPLAYS those ops with `AdvanceTo(line)` as it scans.
* **Line-scoped folds** keep their event lists: a stage COLLECTS its events into a `DirectiveEventLog` (row, line,
  event) and `ToTimeline(ops)` REPLAYS the op program over them through the stack — a per-row carrier saves "how
  many events were in effect" and restores by REVOKING every event recorded since, at the POP line. The binder folds
  a `DirectiveTimeline<T>` with one extra test (`InEffectAt` / TurnState's `RevokedFor`); events are never reordered
  or synthesized. A timeline keeps its events AND its op program, so its revocations are always a replay, never a
  patch — which is what lets a later phase add ops only it can place (`WithStackOps`, below).
* **Group-prefix values** (COBOL-WORDS, LEAP-SECOND) replay the ops up to the first compilation unit — the point
  §2023:7.3.10.3 SR1 / §2023:7.3.17.3 SR1 close the region — and take the state in effect there.
* **The compilation-variable table is ALSO a timeline** (kb/Work PB1368). The conditional-compilation driver holds the
  live `_defines` map for the directives it evaluates (IF / EVALUATE / DEFINE / DISPLAY operands), but §2023:7.3.11.4 GR1
  permits two uses OUTSIDE conditional compilation — "in any compiler directive where a literal of the category
  associated with the name is permitted … or in a constant entry where the FROM phrase is specified" — and each must
  read the table AS OF ITS OWN LINE ("in text that follows a DEFINE directive"), so a final map is the wrong product.
  The driver records every change a DEFINE made as a `CompilationVariableEvent` (resultant line, name, `CtValue` or
  null for OFF / a value-less PARAMETER, the operand as written) at the encounter's line; `Frontend.Preprocess` collects
  them under the DEFINE row and replays the PUSH/POP program over them like any other timeline
  (`DirectiveResults.CompilationVariables`, claimed by the `DefineDirective2002` registry entry; GR14's implicit ops
  join through `WithStackOps`). The ONE fold is `CompilationVariableTimeline.DefinitionAt(name, line)` — the per-name
  `TryLastInEffectBefore`. Readers: `CobolWordsDirectiveProcessor` (a word in a literal slot is a variable defined
  before the directive, screened by SR2 as the literal its DEFINE wrote) and `ConstantOperandEvaluator.BindConstantFrom`
  (§2023:13.10.3 SR8 / §2023:13.10.4 GR1–GR2).
* **`DirectiveStateRegistry`** accounts for every pushable row: carried (naming the stage types and the
  `DirectiveResults` members) or, with its rule, why this compiler holds no state (LISTING — no listing is produced,
  §2023:7.3.18.3 GR1; DISPLAY — stateless; CALL-CONVENTION — no state implemented; FLAG-85 /
  FLAG-NATIVE-ARITHMETIC — removed at 2023, the only edition with PUSH). `DirectiveStateStackTests` is the drift
  gate: the registry equals the pushable set, every carrier is a real stage, every `DirectiveResults` member is
  claimed, and every carried row has a PUSH/change/POP behavioural case.

* **The implicit PUSH ALL / POP ALL of §2023:14.9.28.4 GR14** ("An implicit PUSH ALL followed by TURN OFF ALL is
  assumed at the end of imperative-statement-1. Immediately preceding the END PERFORM phrase, there is an implicit
  POP ALL …") go through THIS mechanism (kb/Work PB1004, PB1066). Only the parse tree can place them, so the FRONT
  END collects them after the parse (`ExceptionPerformDirectiveScope.ImplicitOps`, in `Frontend.Preprocessor`: PUSH
  at imperative-statement-1's last line, POP at the END-PERFORM line, token order on a shared line; the Format-3
  test is `Frontend.Parsing.PerformFormat.IsFormat3`, the one discriminator the binder and the edition gate also
  ask) and delivers them to BOTH places pushable state lives:
  - **the post-COPY line-scoped timelines** — `DirectiveResults.WithStackOps` replays them with the written ops into
    EVERY event timeline, so a TURN, REF-MOD-ZERO-LENGTH or FLAG-02/14 written in a WHEN or FINALLY phrase is
    revoked at END-PERFORM, and one written in imperative-statement-1 (before the PUSH) survives. `Frontend.Directives`
    carries the replayed timelines; the binder folds them as given. `ExceptionPerformDirectiveScopeTests` holds the
    drift test that every `DirectiveTimeline<T>` member is replayed.
  - **the conditional-compilation driver's state** — the compilation-variable table (§2023:7.3.22.4 GR3: "all instances
    of that directive are pushed") and the frontend-inline FLAG options. The driver runs BEFORE the parse, so
    `Frontend.Parse` is a FIXED POINT: `ConditionalCompilationProcessor.Manipulate` returns the resultant text with
    every state ENCOUNTER (`StateEncounter`: its resultant line and whether it changed the driver's state — each
    directive and, while a source listing is produced, each library text's start and end, where §2023:7.2.3.4 GR5 reads
    the LISTING state; DESIGN-listing.md section 4.4), the parse places the
    ops, `ConditionalCompilationResult.KeyImplicitOps` keys each op to the first encounter on a later line
    and drops every PUSH/POP pair that encloses no state change, and the text manipulation re-runs with that program
    (the driver applies a keyed op immediately before its encounter, through its own `DirectiveStateStack`) until
    the parse places the program it was run with. An ordinary source — no DEFINE, FLAG or PUSH/POP inside a handler
    — converges on the first pass with no re-run. Each pass settles at least one more encounter (an op changes only
    the text after the first directive whose state it changes), and a pass that does not parse is final unless its
    recovered tree places ops the pass did not run with (the bootstrap below). Only the
    converged pass's diagnostics are reported. The encounter lines are exact across COPY (the driver tracks the
    output-frame line at which each copybook's expansion is spliced — `ExpandCopiesOneLevel` hands the splice
    offset to the callback) and across REPLACE (`ReplaceStatementProcessor.ReplaceLineMap` runs the REPLACE pass over
    line-index origins; a line REPLACE removed or joined maps to where that text now starts).
  - **the reference-format normalizer's state** — the SOURCE FORMAT in force (§2023:7.3.22.4 GR2: ALL includes it), the one
    pushable state settled before every other stage, because the §2023:6.5 logical conversion reads the PHYSICAL lines in
    order with the format as state. The same fixed point covers it, keyed in the normalizer's own frame:
    `ImplicitFormatOps.Place` maps each op from the resultant-line frame through the source-line map to its FILE and
    PHYSICAL line (each file — the compilation group and every library text — is converted by its own walker with its
    own format state, §2023:7.3.24.3 3 and 5), keeps only a bracket that encloses a written format directive of that file
    (`ReferenceFormatMap.DirectiveLines`; a pair across two files is kept by neither), and the walker
    (`LogicalLineConverter.FormatSegments`, through the same `DirectiveStateStack` the written `>>PUSH`/`>>POP` use)
    applies each op as a BOUNDARY between physical lines (`ImplicitBoundaries`): the PUSH after the line that ends
    imperative-statement-1, the POP BEFORE the line that holds END-PERFORM — so the restored format governs the
    END-PERFORM line itself ("immediately preceding the END PERFORM phrase"; §2023:7.3.24.3 1: a format governs the text
    following the directive). `Frontend.Parse` re-normalizes each pass and `CopyProcessor` hands each library text its
    own ops. **Bootstrap:** the unrestored format often makes the text after the handler unparsable (a free-form
    `END-PERFORM` read as a sequence area), so a pass that did not parse reads its ops off the parser's RECOVERED tree
    and, where the recovered construct has no END-PERFORM token, `Frontend.LocateEndPerform` finds the phrase in the
    PHYSICAL text (the first `END-PERFORM` word after imperative-statement-1 outside a comment line and outside a nested
    PERFORM that parsed). That is a guess, verified by the fixed point: speculative re-runs are made while they place
    ops the previous run did not have (each settles at least one more bracket; at most `SpeculationBound` — the
    directives the text holds, plus two), and if none parses the FIRST failure's diagnostics — the source's own — are
    reported. The TURN OFF ALL half is
    `TurnState.WithAllDisabledFrom` (the handler floor) in `EcBinder`.
* **Where the ALL form may be written** (§2023:7.3.22.3 SR3 / §2023:7.3.20.3 SR3: "only in a compilation unit, between clauses
  in divisions other than the procedure division, and between statements in the procedure division") is decided by
  `Validation/DirectivePlacementPass (renamed from PushPopAllPlacementPass, kb/Work PB1065; it also judges FLAG-02/14 and the LEAP-SECOND/PROPAGATE placement rows)` from the directive sites (`DirectiveSite.AllForm`) and the parse tree: the
  directive's position is the gap between the tokens around its line; outside every unit, or inside the innermost
  `…Clause` / statement context spanning the gap (unless the gap is a boundary of a nested one), draws the §2023:4.2.2
  warning COBOL2344 (kb/Work PB1005). A reference-format note that belongs here: §2023:7.2.1 Step 1 REQUIRES a SOURCE
  FORMAT directive in the false path of an IF/EVALUATE to be processed, which is why the normalizer runs over the
  whole text before conditional compilation (kb/Work PB1006, retired).

### 3.7 Parse-tree consumption — `Cst/` extension members (D6)

**Contract problem:** a read the binder repeats over a raw generated context (a positional `GetText()`, a clause
classification) written at each site drifts when a grammar rule changes.

**Target (amended, kb/Work PB2731):** the binder and the validation passes read the generated contexts directly,
through `frontend.parse` (DESIGN-architecture-review §8.1 places `Cst` and `Generated` in that one layer and allows
`compiler.binding` and `compiler.validation` to depend on it). A read that carries a RULE, and that more than one site
would otherwise write, lives in `Cst/` as an extension method of the generated context it reads (a classic `this` extension:
the inventory's two code-location resolvers name a member of a static class, and a C# 14 `extension` block has no
name they agree on, kb/Work PB2731), beside the rule tables (`DataClauseKind`, `ClosedFormats`, `ClauseCardinalities`, `ParagraphPeriods`):

```csharp
// Cst/DataDescriptionCst.cs
public static class DataDescriptionCst
{
    public static int? Level(this CobolParserCore.DataDescriptionEntryContext ctx) => …;
    public static IReadOnlyList<CobolParserCore.DataDescriptionClauseContext> Clauses(this CobolParserCore.DataDescriptionEntryContext ctx) => …;
    public static DataClauseKind WrittenClauses(this CobolParserCore.DataDescriptionEntryContext ctx) => …;   // §2023:13.16.3's permitted-set rules
    public static DataClauseKind Kind(this CobolParserCore.DataDescriptionClauseContext ctx) => …;
}
```

There is no wrapper type: the presence-only predicates are the generated accessors themselves, and a typed read sits on
the same object, so a binder has ONE way to read a clause. Members are 1:1 with grammar rules and hold no semantic
state. A grammar rule rename is a compile error in the one `Cst/` file that reads it. What crosses past binding into the
model and the bound tree is not a parse context (kb/Work PB2398).

The `VersionConformancePass` does not consume the parse tree at all — it walks the *bound* tree (each bound
node carries a `.Syntax` back-reference for spans and construct ids), so it needs neither the façade nor the
generated visitor. The façade is for the *binder*.

### 3.8 Diagnostics model — one `Diagnostic` type

The frontend already has the good pieces: `Diagnostics/DiagnosticDescriptor` (a typed
`{Code, MessageTemplate}` record whose `Format` is the one composition of its message; every frontend descriptor is an
error, so it declares no severity, kb/Work PB2624) and `DiagnosticDescriptors` (a registry:
`COBOL0303`, `COBOL2072`, `CBL3620`, …) — `Diagnostics/DiagnosticDescriptors.cs`. This is exactly the
model the *compiler* side lacks (its 163 codes are bare strings — the understandability-critique HIGH). The
target:

1. **`DiagnosticBag`** (frontend) becomes the ONE diagnostic collector for the whole pipeline; its
   `Diagnostic` carries `{DiagnosticDescriptor, SourceSpan, args}` (code + location + severity structured all
   the way to the CLI). It moves namespace to `WiseOwl.Cobol.Frontend.Diagnostics` (D8).
2. The compiler-side `EditionContext.Diagnostics`/`Warnings` `List<string>` accumulators are replaced by this
   `DiagnosticBag` (owned by DESIGN-edition-framework.md / DESIGN-driver.md; the frontend provides the type). The
   frontend's descriptor-registry pattern is the template the compiler's 163-code registry adopts.
3. `DiagnosticDescriptors` is the frontend's registry; construct/edition codes (the COBOL0900 band) are
   sourced from `WiseOwl.Cobol.Editions` so frontend and compiler emit identical wording (one message, two emit
   layers — the EditionGateHints remark's own goal, achieved structurally).

### 3.9 Error recovery

- The two-stage SLL(bail)→LL(recover) strategy stays.
- ⛔ **Every fact the parse layer derives from the generated grammar has one home, `Parsing/ParserGrammarFacts.cs`
  (kb/Work PB6454, PB6458).** The statement openers, the block follows of a statement, the explicit scope terminators,
  the rules that end at a separator period and the tokens they hold, a unit's sole opener, the residue-run tokens, the
  states whose closure reaches the error production, the header words, the WHEN OTHER rules, the figurative families,
  the user-word spellings, the whole literals, the entry-name-only words, the tokens after a nested statement and the
  context-free FOLLOW sets are each read from `CobolParserCore._ATN` once, never from a recognizer argument, and
  memoized one of two ways: a `Lazy<T>` for a fact over the whole grammar, a `PerIndex<T>` (an array indexed by rule
  or state, a value written before its flag) for a fact per rule or per state. The states of a rule are listed one way
  (`StatesOf`), and every epsilon closure is the one walker `Closure(state, ClosureEdges)`, whose argument says
  whether it enters calls (stepping over a nullable one), follows predicate edges and expands a rule's stop state; a
  change in how one of those edges is treated is made once. `CobolErrorStrategy`, `AdmittedKinds`,
  `CobolParserCoreBase`, `ReservationGateRewriter` and `TokenRetypes` read the facts; the drift tests that sweep a fact
  read its observation member (`PeriodTerminatedUnits`, `ScopeTerminatorWords`).
- ⛔ **The SLL pass carries NO error listener** (kb/Work PB396). SLL is an APPROXIMATION of LL: it can fail on
  input full LL prediction accepts, and when it fails the LL pass re-derives every diagnostic from token 0. A
  listener attached across both passes therefore reported each real syntax error TWICE — once in ANTLR's own
  wording (`BailErrorStrategy` inherits `DefaultErrorStrategy.ReportError`), once in `CobolErrorStrategy`'s —
  and reported a FALSE error whenever SLL was merely the weaker predictor. `Frontend.Parse` now attaches
  `CobolErrorListener` inside the LL retry only, so the authoritative pass is the only one that diagnoses.
- `CobolErrorStrategy` keeps its COBOL-intent heuristics (`GuessCobolIntent`) — these are genuinely
  useful and not duplicative. ⛔ **A hint states only what is true, and is keyed on token TYPES and the parser
  state, never on a word's spelling** (kb/Work PB2770): the "may not be supported" hints COBOL0101-0107 fired on a
  word wherever the parse failed at it and claimed limitations the compiler does not have, so they are deleted
  (0104-0106 by DEVLOG 232, 0101-0103 and 0107 by PB2770), and so is COBOL0304 "missing period after paragraph
  name", keyed on a token's text containing ".MOVE" and its siblings — text no COBOL word can hold (ISO §2023:8.3.2.1),
  so it fired only on a literal or a PICTURE string. **The one exception is a SUPPRESSION, not a hint:** the
  missing-period guess (COBOL0307) stays off a word spelled `END-…` (`CobolNames.StartsWith`) whether or not the
  word is a scope terminator, because whoever wrote `END-INVOKE` (no ISO word, kb/Work PB758) or `END-OF-PAGE` at a
  sentence end meant to close something; there the spelling is the evidence, and keying it on the token type
  turns the `pb758-invoke-end-invoke-*` negatives into a false "A period may be missing". No hint is ever ADDED
  because of a spelling, with ONE exception that is not a guess and is not a hint: an embedded precompiler block, a
  word EXEC that a word follows, through the first END-EXEC of the unit (no SEPARATOR period between, §2023:8.3.5 SR3,
  so the period of a qualified SQL name `T.A` is block text; kb/Work PB4341). ISO/IEC 1989 defines no EXEC construct
  and §2023:4.2.14 names precompilers as components outside the implementation. ⛔ **The block is one token from BEFORE
  the first reader of the stream** (`EmbeddedBlockReading.Read`, called by `Frontend` after the token rewriters and
  before the screens): the EXEC becomes an `EMBEDDED_BLOCK` token spanning the block (a parser `tokens {}` type no
  lexer rule emits) and the rest moves to the `EMBEDDED_BLOCK_TEXT` channel, which the parser does not read and the
  separator, literal, PICTURE and word-character screens skip (`ProgramText.Holds`, the one test those four readers
  ask, with PB1705's `ABSENT_DEBUG_LINE`). Where a statement may begin, the grammar takes the token as
  `embeddedBlockStatement` (one `statement` alternative), the statements the precompiler writes in its place, so a
  block that is the only statement of an IF's or an ELSE's branch, a WHEN, an inline PERFORM or an AT END phrase
  leaves that construct whole (§2023:14.9.19.3 SR1); elsewhere (an entry of WORKING-STORAGE) `CobolErrorStrategy.Sync`
  consumes it as nothing (`SkipsEmbeddedBlock`, with the period after it where the block was the whole entry,
  `WasAWholeUnit`), and a report at the token is the block's own fault, never a second diagnostic. The reading
  reports COBOL5818 once per block after the parse, placed among the parse's reports by position, and a source that
  holds a block never parses. An earlier shape (review R1-1, R1-2) found the block only at a parse decision whose walk
  could not read it as COBOL and consumed it as nothing: a block that was a branch's only statement left the
  construct without its statement (a false COBOL0306 at END-IF), a prediction made before the block that looked into
  its text chose a reading only that text allowed (`WHEN 1 EXEC SQL …` read the class condition "1 IS EXEC", then a
  false COBOL2073 at WHEN OTHER) or failed before the block was met (`WHEN OTHER EXEC SQL …`), and the scan's stop at
  any period left `T.A` unrecognized. Made before the parse, every prediction sees the token. EXEC and END-EXEC are not
  reserved (§2023:8.9), so the source reads EXEC as an opener only when no EXEC of it is a COBOL word; one that is (a
  declaration `01 EXEC PIC X.`, a reference: an EXEC with no word after it, or a reserved word) means the source writes
  EXEC as a COBOL word, and it is read as COBOL throughout, as the standard reads it (`DISPLAY EXEC SQL END-EXEC.` names
  three data items). `EmbeddedBlockReading.Scan` tells the three apart: EXEC, a word, and an END-EXEC before a
  separator period is a closed block (COBOL5818); EXEC, a USER-DEFINED word (SQL, CICS, DLI are reserved in no edition)
  and a separator period (§2023:8.3.5 SR3) before any END-EXEC is a block left unterminated (COBOL5842, kb/Work PB4381),
  taken through the text before that period and one token like any block, so the blocks that do close stay blocks;
  anything else is a word. The unterminated shape is a CANDIDATE only: a declaration that takes a list of user-defined
  words (`INDEXED BY EXEC IDX.`, `SYMBOLIC CHARACTERS EXEC BEL ARE …`, any operand list) has the same one, and no lexical
  rule or list of declaration positions can tell them apart (review R1-1). Only when the scan finds such a candidate and
  no EXEC that is certainly a word, `Read` asks the parse (`Frontend.ParsesCleanly`: one whole parse of a copy of the
  stream with every EXEC a COBOL word); a source that parses cleanly that way is COBOL, EXEC a word, and one that does not
  holds the unterminated block. A source of closed blocks alone, and every source with no candidate, pays no parse. Every token of a block that is COBOL text moves to
  `EMBEDDED_BLOCK_TEXT`, whatever its channel (kb/Work PB4384: the HIDDEN-channel semicolon of `A;B` was still judged
  by `SeparatorRule.Violations`). The misplaced-scope-terminator hint (COBOL0306, ISO
  §2023:14.5.3.2) reads from the ATN, once, which `…Statement` rules match each END-x token (`ScopeTerminator`):
  END-SEARCH closes both SEARCH rules, and a word no statement rule matches (END-OF-PAGE, a user word spelled
  END-…) is no terminator. It carries no edition logic: edition diagnosis lives in the
  `VersionConformancePass` (§3.2), and the recogniser call (`CobolErrorStrategy.cs:113`) is gone with the
  recogniser. It hosts the token-keyed vendor JSON/XML→COBOL0313 hint (§3.4), and the two §3.11 arms.
- ⛔ **The report travels typed** (kb/Work PB6461): `ParseErrorDiagnoses.BuildMessage` returns a `ParseError` (code,
  message), and `CobolParserCoreBase.NotifyParseError` counts it and hands it to an `IParseErrorSink` (`CobolErrorListener`)
  as it is; no `[code] message` string is written or parsed back. The hints and their arms live in `ParseErrorDiagnoses`
  (an ordered `Arms` table, `HintRank`; declared in `CobolErrorStrategy.cs` for now), the recovery's left-statement records in `RecoveryLedger`, the re-simulation in
  `ResimulationWalk` and the fault's facts in `OffendingPosition` (DESIGN-architecture-review §8.3 (11)).
- ⛔ **A parenthesized group is atomic to recovery** (kb/Work PB2152; ISO §2023:8.3.5 SR4, parentheses only in balanced
  pairs). `CobolErrorStrategy.ConsumeUntil` consumes a group it meets while resynchronizing WHOLE, through its
  balancing ')' of any of the three paren twins (stopping early at the separator period or end of file), and
  `SingleTokenDeletion` never deletes a '('. Once the reference paren became its own token (kb/Work PB2113) the
  integer inside `05 A(1)` or `X(3)` resynced as a level-number and the orphaned ')' reported a second, spurious
  error; the behavior-neutrality oracle caught it, and `ParseRecoveryParenGroupTests` pins the count.
- ⛔ **The token that ends an empty required block is never deleted** (kb/Work PB911; ISO §2023:5.2.6.2, §2023:5.2.6.3).
  `SingleTokenDeletion` declines when `OffendingPosition.EmptyBlockOwner()` names an owner at the token (one statement
  written there would let it follow: the owner's END-x or next WHEN/FINALLY phrase). Deleting it because the token after
  it can begin a statement made that statement the block's body, and a PERFORM, whose END-PERFORM is required, then drew
  a second COBOL0001 at the next period; IF, EVALUATE and SEARCH, whose terminators are optional, hid it.
  `RequiredImperativeStatementDriftTests` reads every rule that calls `statementBlock` from the ATN and requires an
  empty-block witness for each, drawing exactly one COBOL2072 at both nesting depths.
- ⛔ **A token the missing element would let follow is never deleted** (kb/Work PB4133; ISO §2023:5.2.6.2, §2023:5.2.6.3).
  ANTLR deletes the token at a required element when the token after it is what the rule expects. A STATEMENT written
  where a header operand is required satisfies that test (`IF DISPLAY "X" END-IF`: the `"X"` is a legal condition), and the
  repair made a different program: an IF with an empty block (a false COBOL2072 after the true COBOL0001), a key list
  taking F1 for its key and meeting GIVING where USING was due (`MERGE SW ON ASCENDING KEY USING F1 F2 GIVING F3`).
  `SingleTokenDeletion` therefore declines when `TheMissingElementLetsItFollow`: the token may follow the element the parser
  stands before, in the real context. The element is, in turn, the token a matching state takes or the block a block-start
  state opens (the tokens that follow the state after it: ANTLR's own single-token INSERTION test, so a token insertion
  would take is never deleted instead), and the whole rule when it has consumed nothing yet (the follow of the rule: the
  condition is missing though the parser stands at the first, optional, sign of an operand). The PB911 test above is the
  same finding for the block an owner's terminator ends, which sits one element downstream of the state the parser stands
  at. Both Sync (a decision) and `RecoverInline` (a match) reach it through the one override.
  `ParseRecoveryDeletionTests` pins the count.
- ⛔ **The verb of a complete next statement is never deleted where the open statement could have ended** (kb/Work
  PB4286; ISO §2023:14.9.31.2). The PB4133 test asks what may follow the ONE element the parser stands before, so a statement
  missing two required elements in a row slipped past it: after `RECEIVE FROM W-X GIVING` (identifier-1 and data-name-2,
  both unbracketed) the next statement's verb is not in identifier-1's follow, `DISPLAY W-Y.` lost its DISPLAY to the
  deletion (W-Y fits identifier-1), and the period drew a false second COBOL0001 where data-name-2 was due.
  `SingleTokenDeletion` also declines when `BeginsTheNextStatement`: the base deletion would act, the token may follow
  the innermost open `statement` completed, in its real context (the ATN's follow from where it was called), and it
  begins a statement that is a complete reading (`CobolParserCoreBase.ReadStatementAt`, PB3248's test). A reserved word
  written as the operand begins no statement that parses, so it is still deleted as the refused name.
- ⛔ **A recovery that makes no progress is one at the same state of the same CALL** (kb/Work PB4286). ANTLR's
  `Recover` consumes one token first when the last recovery stood at this token and this ATN state, keyed on the state
  alone, and a rule called twice in one statement fails at the same state in both calls: the missing identifier-1
  resynchronized at the DISPLAY above and the missing data-name-2, the same `dataReference` state, then consumed it, so
  the next statement was lost into the RECEIVE's tail and a fault in it went unreported.
  `CobolErrorStrategy.Resynchronize` keys the guard on (state, invoking state): a loop failing again re-enters the same
  state from the same call and still consumes, and at one token the pairs are finite, so every recovery still makes
  progress. `EndErrorCondition` clears it as the base clears its own.
- ⛔ **Inside a unit that ends at a period, a token only the structure AROUND the unit takes is a resynchronization
  point only where that structure resumes** (kb/Work PB4299; ISO §2023:14.4.3). ANTLR's recovery set is the union of what
  may follow every rule on the stack, one token deep and predicate-blind, so the rules around a sentence put a
  paragraph header's first token, a user-defined word, in it. A fault whose sentence tail held such a word with no
  period after it (`IF A = 1 THEN ADD TO A END-IF.`) stopped there, the paragraph list could not take the word, and the
  procedure division's own recovery swallowed every later sentence and its faults. `ConsumeUntil` now splits the set:
  what the rules from the parser up to the innermost period-terminated unit hold (`UnitTailDiscard.HeldWithin`, plus
  what the caller added, a loop's continuation) still stops it; a token held only by the rules around the unit stops
  it only where `UnitTailDiscard.Resumes` holds (the tail discard's two-token test, so `word.` is the unit's own last
  operand, never a header). The unit's period then ends the sentence and the next one is parsed afresh.
- ⛔ **A construct whose own prediction failed ahead of it is not re-parsed from its first token** (kb/Work PB4299
  R10). Where the rule that failed began at the decision's first token and every alternative died later (`ADD TO
  "X"`), `Recover` consumes that first token before resynchronizing: resuming at it, every enclosing list predicted the
  same malformed statement again and gave up in turn, so the IF around it ended and its ELSE branch and END-IF were
  parsed as the sentence's. Not where the report retyped the word ahead for a fresh parse (PB4218), never a period.
- ⛔ **The terminator of a statement the recovery left is that statement's own** (kb/Work PB4382; ISO §2023:14.5.3.2 GR1,
  §2023:14.5.3.3 GR1, its item c). A fault caught by the rule of a statement an explicit scope terminator closes ends that rule (the
  generated rule reports, recovers and returns): `IF W-N = 1 ELSE …` fails at the THEN?/block decision of the IF itself,
  so the IF returned and its END-IF met no open IF, a false COBOL0306. `Recover` records each such statement it leaves
  (and the statement a consumed first token opens; `Report` does the same for the constructs a prediction closed early
  when it carries a report into them), and a terminator of that statement's kind later in the same unit that no open
  statement owns (hint 13's test), no separator period between, is consumed with the statement's tail and reported nothing: the most recent record of its kind first,
  as §2023:14.5.3.2 pairs a terminator with the most recently preceding unterminated statement. `NoteLeft` is the one place a
  record is made: once per statement (the carried report and the failed rule name the same one), and not for a statement
  whose fault stands AT its own terminator (`IF W-N = 1 END-IF`: the empty block is that one fault, the END-IF is consumed
  with it by `Recover`: left to the resynchronization, an ENCLOSING statement whose recovery set holds the same word would
  take it; a terminator met later is a stray one, COBOL0306). A record keeps the nearest enclosing statement of ANOTHER kind
  and dies with it: that statement's terminator terminated the left one too (§2023:14.5.3.2 GR2), so a later terminator of the
  left one's kind is stray (`PERFORM … IF A END-PERFORM DISPLAY "X" END-IF`); an enclosing statement of the SAME kind is
  no boundary (§2023:14.5.3.2 GR1: the first END-IF is the left IF's wherever the parse nested it). `NoteLeftBefore` records the
  statement the prediction ended before the malformed one (`IF A IF B END-IF END-IF`: the outer IF's block cannot take the
  inner IF, so the outer is left too, and its END-IF is its own). The grammar keeps
  `statementBlock` non-empty (PB396); the empty block is still named by hint 0a.
  **The terminator the recovery consumed as a statement's own ENDS the recovery** (kb/Work PB4438, PB4436): the statement
  is complete with it, as if its rule had matched it, so `Recover` (the terminator the fault stood at) and `ConsumeUntil`
  (the terminator `EndsAStatementTheRecoveryLeft` suppressed the report for, in the loop recovery of `Sync` or in the
  recovery of a rule inside the sentence) consume it, end the error condition (`ReportMatch`, as `Match` does) and
  return: the resynchronization went on to the period or the recovery set, and swallowed a stray terminator written
  directly after it (`IF W-N = 1 END-IF END-IF.`), or an enclosing statement's own END-IF (`IF A DISPLAY "X" IF B END-IF
  END-IF DISPLAY "Y" END-IF.`, the outer record then took the true stray one as its own). The ANTLR error condition that
  `ReportMatch` ends is what silences the next report, so without it the stray one drew nothing either. A unit that ends
  at its period (the sentence) is the exception: it returns before the period, so its tail is still discarded to it.
  **A record lives while its statement awaits its terminator** (PB4437): the statement enclosing a left one, and the left
  one itself, die only by ending in their own terminator (`EndedWithItsTerminator`: the last child of the returned
  context is a terminal that terminator closes), not by merely having returned, which the optional END-x lets any
  statement do wherever the next token is not its own. A statement list that cannot go on (`Recover` in a
  `statementBlock`: `EVALUATE W-N WHEN 1 IF … ELSE DISPLAY W-A END-IF DISPLAY "X" END-EVALUATE`, where the WHEN group's
  block cannot take the left IF's END-IF) ends the block of its owning statement, which is recorded left too
  (`OwningStatement`), so its END-EVALUATE is its own and the IF's END-IF, whose enclosing EVALUATE has returned without
  its terminator, is the IF's.
  **A terminator an OLDER open statement's optional END-x would match is the left statement's** (PB4447; ISO §2023:14.5.3.2 GR1,
  §2023:14.5.3.3 GR4): `IF A EVALUATE W WHEN 1 IF B ELSE DISPLAY X END-IF DISPLAY "Y" END-EVALUATE END-IF.` The left IF B's ELSE
  and END-IF were taken by the OUTER IF A (its recovery set holds the ELSE, and its optional `END_IF?` decision matched
  the END-IF with no failure), so the EVALUATE was closed early with no record and its END-EVALUATE drew a false
  COBOL0306 (and so did an END-SEARCH, END-ADD, … inside any IF). Two places make the nearest unterminated statement
  win. `Recover` consumes a fault's own phrase word with it (the ELSE `IF B ELSE` faulted at: the failed statement is
  "the most-recently preceding unterminated statement" the phrase may associate with, §2023:14.5.3.3 GR4), as it consumes the
  terminator the fault stood at. And `Sync`, which the generated parser calls before every optional END-x and every loop
  decision, consumes a scope terminator as a left statement's own (`ConsumesALeftStatementsTerminator`) where a statement
  of its kind is OPEN on the parser's stack and a record due began AFTER it: the newer statement owns the terminator, so
  the open one never sees it, and the statements between go on as written. Where no statement of the kind is open the
  terminator is unowned, which `EndsAStatementTheRecoveryLeft` answers at its report.
  **The next phrase of a containing statement ends the left statements inside it** (PB4447 review R1-1; ISO §2023:14.5.3.3 GR4
  b): a conditional statement contained within another is terminated by "the next phrase of any containing statement"):
  `IF A IF B ELSE DISPLAY X ELSE DISPLAY Y END-IF END-IF.` The left IF B took the one ELSE its format prints, so the
  second is the open IF A's; the parse takes it without a failure, and B's record would then take the first END-IF
  (`ConsumesALeftStatementsTerminator`) and leave A the second, hiding the true stray. So `Sync` first runs
  `EndsLeftStatementsAtAContainingStatementsPhrase`: where the token is a phrase word an OPEN statement takes
  (`OpenStatementTaking`: the first rule invocation outward from the parser's position whose own next tokens hold it,
  and the nearest terminated statement at or above), the records begun after that statement are decided newest first:
  the word is the next phrase of the first whose format permits it (recorded in its `Phrases`, so a second occurrence
  decides the other way), and a record whose format does not is ended by it and retired (an EVALUATE's WHEN ends a
  left IF the same way). Only a PHRASE does this (review R2-1): a token in the first set of `statement`
  (`BeginsAStatement`) is the start of the next statement of a containing block, which the open statement's block takes at a
  synchronization point inside the statement before it (a MOVE's receiving list, a DISPLAY's operands), and it ends no
  record. **Not covered, a lead:** an open statement the parse let take a phrase that the ideal
  reading gives the left one (`IF A IF B NOT <> 1 DISPLAY C ELSE D ELSE E END-IF END-IF`: the parse's A took the first
  ELSE) has no phrase left for the second, which is reported where the ideal reading has none to report.
  **A fault deep inside a statement ends every list around it early** (PB4447): the SLL prediction that died inside the
  innermost malformed statement ended the preceding statement of EACH enclosing list before the statement that holds it
  (`IF A DISPLAY "Z" IF B IF C ELSE … END-IF END-IF ELSE DISPLAY "Y" END-IF`: IF A ended before IF B), so `NoteLeftBefore`
  climbs the enclosing statements, not only the nearest, and records each preceding unterminated statement that ends in
  a block. Without the record the left IF A's ELSE drew COBOL0001 and its END-IF a false COBOL0306.
  **A phrase word of a left statement is its own, while its format permits another occurrence** (PB4436 branch review R1-1,
  PB4449; ISO §2023:14.5.3.3 GR4: "Any phrase encountered is the next phrase of the most-recently preceding unterminated
  statement with which that phrase may be syntactically associated. If all permitted occurrences of a phrase have already
  been specified for a given statement, a subsequent occurrence of that phrase is not syntactically associated with that
  statement"). Ending the error condition at the consumed terminator unmasks the failure at the next phrase word of an
  enclosing statement the prediction already closed early (`IF A DISPLAY "Q" IF B END-IF ELSE DISPLAY "Z" END-IF.`: the ELSE,
  a WHEN or a WHEN OTHER of an EVALUATE or SEARCH after a malformed IF). `Report` suppresses it
  (`ContinuesAStatementTheRecoveryLeft`, after the terminator test) when a record still due something takes the phrase
  (`IsTheNextPhraseOf`), under the same record hygiene as the terminator test (`TakenByALeftStatement`), and only where
  the statement before the word is complete (`AStatementMayEndBefore`: `IF A MOVE B TO ADD 1 TO ELSE …` is the ADD's own
  fault at the ELSE). **Which phrases a format permits, and how often, is the ATN's, read by a walk.** Each record holds
  the phrase words taken for it (`LeftStatement.Phrases`: the ELSE `Recover` consumed at the fault, and each one `Report`
  suppressed), and the word is its own where `ResimulationWalk.AfterABlockOf(rule)`, seeded after every imperative block
  of the statement's rule (`BlockFollows`: each `statementBlock` call in the rules the statement reaches, with the frames
  of the calls on the way, never into a nested statement), takes the earlier phrases and then this one
  (`TakesPhraseAt`: the phrase's words, one token at a time, up to the first position that takes a statement, then one
  CONTINUE for the block, whatever statements really stand there). A second ELSE, or a WHEN or WHEN OTHER after the WHEN
  OTHER, is then taken by no record and reported as the same word is after a statement the parse did not leave (COBOL2269,
  COBOL2073), naming the IF or EVALUATE (`NameOfALeftStatementPrinting`), not the statement before it. The word is the one
  fault re-met, not a tail to discard: the recovery goes on, so a genuine later fault in the sentence is still reported.
  Not covered: the paired conditional phrases (`NOT ON SIZE ERROR` twice after a left ADD, READ, …) are one
  `conditionalPhrases` loop whose occurrences a PREDICATE counts (`ConditionalPhraseAssociation`), which a walk does not
  evaluate, so a repeat of one after a left statement is still silent (kb/Work PB4489).
- ⛔ **COBOL2073 names a WHEN OTHER phrase only where it IS misplaced** (kb/Work PB4300; ISO §2023:14.9.13.2, §2023:14.9.28.2
  Format 3, §2023:5.2.7). Hint 0b decides from the construct around the parser (`WhenOtherPlacement`: the innermost rule that
  calls a WHEN OTHER rule, both read from the ATN): a phrase is misplaced where the construct already holds one (the
  parse stands inside it, or it is a child) or holds no WHEN group before it. After a WHEN group and before any WHEN
  OTHER it is in its place, and the fault is before it: a statement missing its operand (no 0b hint), or, where the
  parse took the WHEN as the group's next selection phrase and died at the OTHER, the group's own missing statement
  (COBOL2072 with the owner's name). A prediction that failed ahead of the parser through a construct no rule context
  holds yet (an EVALUATE written inside the tokens it looked at) leaves the placement unread, and 0b says nothing.
- ⛔ **A literal where the next sentence begins is refused as a statement position** (kb/Work PB4425; ISO §2023:14.5.1,
  §2023:14.5.3.1). After `DISPLAY "A".` a literal fails only once every sentence, paragraph and section list has let it pass,
  at the program's end, whose expected set names nothing about a sentence: the bare COBOL0001. Hint 0i, when the
  parser's own admitted set names nothing, asks `OffendingPosition.SentenceMayBeginAt`: the rule whose last token is the
  separator period before the token (a sentence, a paragraph, section or division header), re-simulated over its own
  tokens through its periods (`ResimulationWalk.Over(…, throughItsPeriods: true)`), takes every statement start there.
  Then the refusal is `AdmittedKinds.Refusal` over FIRST(`statementBlock`), the PB4224 statement arm. A user-defined
  word, and an integer (a paragraph-name need not contain a letter, §2023:8.3.2.2 3)), is left to the missing-period guess.
- ⛔ **A foreign word run is refused by the word that opened it; a word its clause could have taken is the clause's**
  (kb/Work PB4301; ISO §2023:12.4.5.1, §2023:13.16.2, §2023:13.18.38.2, §2023:5.2.1). `ClosedFormatPass` quotes a run's OPENING item
  (`SELECT F1 ASIGN TO "f"`: ASIGN) but never runs once a unit has a parse error, and the parse layer used to name the
  token that ENDED the run (the TO, or a phantom level-3 entry's TIMES). `OffendingPosition.ResidueRun` finds the error
  production's node the parser stands inside (the loop's Sync) or has just completed (the data form's run returns at an
  integer, the next entry's possible level-number); `ResidueRefusal` words the row's refusal from the run's opening, the
  hint's `Subject` makes the report stand there (`NotifyErrorListeners` at that token), and the run's tail is the
  refusal's own (`OrphansItsTail`) unless a period would let the sentence at the token follow (`EndsARunBeforeTheNextSentence`:
  `FOO` then `05 C PIC X.`), when the run is refused in a report of its own and the missing period is this one's. A
  run is refused once (`NoteRunRefused`). A word the CLOSED CONSTRUCT before it could have taken
  (`OffendingPosition.ClosedConstructTakes`, the `OCCURS 0 TO TIMES` TO) is no residue: the carried report names the
  incomplete clause at the next token.
- ⛔ **A reserved word where an operand is due names the operand** (kb/Work PB4301, PB4426; ISO §2023:5.2.1). `AdmittedKinds`
  fifth shape: the position takes a user-defined word or a literal and no punctuation or operator (so the element
  before the token is incomplete: `OCCURS 0 TO TIMES`, `DISPLAY WHEN OTHER`), and a reserved word stands there. The
  sentence lists the user-defined word once (the context words `cobolWord` also takes are spellings of it,
  `ParserGrammarFacts.UserWordSpellings`), the words and the literals; the report leaves no tail to discard
  (`DiagnosticHint.LeavesNoTail`), the keyword opens the next element. A set with punctuation (`NUMVAL(A FROM`) is not
  said: an operand is not due after a whole argument. **The parser's admitted set after a completed operand is not the
  set that may follow it (kb/Work PB4426):** the parser leaves its optional phrases early (the condition of an IF, the
  selection object of a WHEN), so the set holds the statements and not AND, OR, an operator or THRU. No arm prints that
  set as an expectation: the statement arm lists nothing, the closed-list arm needs a position with no user-defined word,
  period or statement start, and the operand arm needs a set without punctuation. The continuations are not derived
  from the closed construct (`ClosedJustBefore`'s walk): over `WHEN 1` that walk re-opens the superset grammar (a
  class-name without IS, the sign words), which routes the literal-category arm to "only ZERO", and no sentence prints
  the longer set. An arm that prints a list at such a position must derive it first, and answers that routing.
- ⛔ **A token the construct just before it could have taken is a fault further on, never a kind refused** (kb/Work
  PB4448; ISO §2023:5.2.6.3). `AdmittedKinds.Refusal` answers null first where `whatTheConstructBeforeCouldTake` holds the
  token, for every arm (the operand arm of PB4426 asked it alone). `PERFORM UNTIL c DISPLAY "A" IF W-K = 2 END-IF
  END-PERFORM`: the parser leaves the block before the IF (its prediction died inside the malformed IF), admits END-PERFORM,
  FINALLY and WHEN there, and hint 0i said "unexpected 'IF' … expected END-PERFORM, FINALLY or WHEN", a false claim about
  a statement the block may begin there. Hint 0i is then silent, `Report` carries the report into the closed block to where
  its parse dies, and hint 0a names the IF's missing statement-1, COBOL2072 at the END-IF, as it does inside an IF.
- Recovery beyond that and the sync-point behavior is out of scope for this rearchitecture (the battery does
  not exercise multi-error recovery quality; changing it risks the green net for no measured gain) — but a
  change in the diagnostics a negative fixture produces is visible to the oracle
  (`DESIGN-architecture-review.md` §4.1), so a recovery regression no longer passes unseen.

### 3.10 Closed general formats, and the ONE ERROR PRODUCTION that replaced the vendor catch-all (kb/Work PB487, PB829)

**The rule.** A general format in the standard is a CLOSED list. §2023:4.2.2 makes the general formats and syntax
rules the definition of what may be written, so a word the format does not print is not admissible — and a
compiler that DISCARDS such a word compiles a program its author did not write.

**What was there.** `dataDescriptionClause` ended in
`genericDataClause -> genericClause : IDENTIFIER (IDENTIFIER|literal)*`, a vendor-extension hook matching any run
of words at the tail of a §2023:13.16.2 Format-1 entry. Three harms, all the same harm:

1. the §2023:13.18.1 ALIGNED clause — a REAL clause of that format, with no rule of its own — parsed and did
   nothing, so `05 B2 PIC 1(4) USAGE BIT ALIGNED.` laid out at the wrong bit offset in silence;
2. the bare `01 M MESSAGE-TAG.` that §2023:13.18.60.2 makes legal bound with no usage at all, and the missing
   `PicInfo` escaped the binder into an unhandled `NullReferenceException` in the emitter;
3. every "…the only other clauses permitted are…" rule of §2023:13.16.3 was unenforceable against a word the parser
   never classified — SR12, SR13, SR17 and SR18 alike.

**The replacement.** `unrecognizedDataClause` (`Core/CobolExpressions.g4`; the data division's form of the error
production `unrecognizedClause`, below), an ERROR PRODUCTION placed LAST in the alternative list. It still RECOGNIZES the word run, which keeps recovery local (one diagnostic per entry rather
than a cascade), and every instance is REFUSED by name — **COBOL1941** for this format, naming the word and
citing §2023:13.16.2. Refused at every edition and every strictness: **a vendor extension is admitted only under the
dialect that owns it, never by a catch-all**, and this compiler declares no vendor dialect. The strictness axis
is for documented leniency about REMOVED constructs, which this is not.

**The structural half.** Closing the list is only half the fix, because the §2023:13.16.3 permitted-set rules were
each an `||` chain over whichever local decode flags their author remembered, and each was incomplete. Those
rules now read ONE clause-presence SET — `DataClauseKind` / `DataDescriptionCst.WrittenClauses`, one bit per
Format-1 clause slot — with the permitted/excluded sets written as constants transcribed from the rules' own
sentences. `DataClauseKindDriftTests` reflects over the GENERATED parser and fails, in both directions, when a
`dataDescriptionClause` alternative has no `DataClauseKind` or a mapped context type is no longer produced. That
is what makes the next clause automatic rather than remembered.

**The placement half (kb/Work PB507 / PB512 / PB518 / PB519).** The same vocabulary carries the rules about WHERE
a clause may be written. `ClausePlacementRules.Rules` (`Binding/DataBinder.ClausePlacement.cs`) holds one row per
rule sentence, of five shapes — `ElementaryOnly` (§2023:13.18.40.3 SR1, §2023:13.16.3 SR11), `Residence` (level 1 in named
sections: §2023:13.16.3 SR6 / §2023:13.18.27.3 SR1b for GLOBAL, §2023:13.18.22.3 SR1 for EXTERNAL), `DataNameRequired`
(§2023:13.16.3 SR7, both halves), `NotAtLevel` (§2023:13.18.38.3 SR1a, OCCURS at level 01/66/77/88 — kb/Work PB1260) and
`NotWith` (§2023:13.16.3 SR5) — and TWO sites read it: `BindEntry` applies the
entry-local rows through `ScreenClausePlacement` (level, entry-name, section and the written set are all known
there) and `CheckElementaryOnlyClauses` applies the `ElementaryOnly` rows over the finished forest. A refused
EXTERNAL / GLOBAL clause never reaches `DataItem.HasExternalClause` / `HasGlobalClause`, and those two facts are the
ONLY inputs of `CallBindExternalAndGlobal`'s run-unit re-basing and global-name registration — the post-bind scan no
longer re-derives either rule from the parse tree (it used `continue` filters, which annulled a misplaced clause
without a word, and never read the FILE SECTION). The subject rules of the same two clauses — what the elementary
item may BE (§2023:13.18.8.3 SR1/SR2, §2023:13.18.32.3 SR3; SR4 is §2023:13.16.3 SR18's COBOL1563) — are the `CheckClauseSubjects` pass, after usage
inheritance. `ClausePlacementRules.PlacementAnsweredElsewhere` names, for every clause kind with no row, the site
that owns its placement, and `DataClausePlacementDriftTests` requires every `DataClauseKind` to be answered exactly
once and every `ElementaryOnly` subject to be refused on a group — so a clause added to the grammar is asked where
it may be written.

**The generalization — ONE production, ONE pass, ONE table (kb/Work PB829).** `genericClause` was not one
catch-all; it was one RULE reached from SIX sites spanning EIGHT closed general formats, and PB487's sibling
sweep — which read the grammar by rule NAME — counted four of the remaining five and missed the I-O-CONTROL
paragraph's INLINE alternative, which is not a named `xxxClause : genericClause` wrapper. All eight are now
closed the same way, and the way is structural rather than repeated — and the two computer paragraphs, whose
residue was a DIFFERENT sink (`computerAttributes : ({!objectComputerClauseAhead()}? ~DOT)+`, kb/Work PB830),
joined the table the same way, which is the table doing its job: a tenth format was a table row, not a mechanism.

| § | format | grammar site (alternative list) | code |
|---|---|---|---|
| §2023:13.16.2 | data description entry | `dataDescriptionClause` | COBOL1941 |
| §2023:13.4.5.2 | file description entry (FD) | `fileDescriptionClause` | COBOL1970 |
| §2023:13.4.6.2 | sort-merge file description entry (SD) | `sortMergeDescriptionClause` | COBOL1970 |
| §2023:12.4.5.1 | file control entry (SELECT) | `fileControlClauses` | COBOL1970 |
| §2023:12.4.6.2 | I-O-CONTROL paragraph | `ioControlClause` | COBOL1970 |
| §2023:12.3.7.2 | SPECIAL-NAMES paragraph | `specialNameEntry` | COBOL1970 |
| §2023:12.3.5.2 | SOURCE-COMPUTER paragraph | `sourceComputerParagraph` (after the name) | COBOL1970 |
| §2023:12.3.6.2 | OBJECT-COMPUTER paragraph | `objectComputerClause` | COBOL1970 |
| §2023:12.3.2 | configuration section | `configurationParagraph` | COBOL1971 |
| §2023:11.2.1 | identification division | `identificationParagraph` | COBOL1971 |

- **ONE production, in two forms (kb/Work PB3390).** Every site spells the error production LAST: the data
  division's three lists (`dataDescriptionClause`, `fileDescriptionClause`, `sortMergeDescriptionClause`) spell
  `| unrecognizedDataClause`, every other list `| unrecognizedClause`. The two differ in ONE thing, the literal shapes
  that begin with an unsigned integer (`residueInteger`), which only `unrecognizedClause` holds — because only after
  the data division's lists may the next entry's level-number (ISO §2023:8.3.2.2.13) follow the period, and one production
  cannot hold a token in one list and refuse it in another. The run's pieces (`residueOpening`, `residueItem`,
  `residueInteger`) are called from the two forms and nowhere else. `ClosedFormats.ErrorProductionRules` is the one
  place the parse layer learns the two rules.
- **ONE table.** `Frontend/Cst/ClosedFormats.cs` keys the format's §, subject, noun (`clause` vs `paragraph` —
  the §2023:12.3.2 and §2023:11.2.1 lists are lists of PARAGRAPHS, and calling one a clause sends the reader to the wrong
  subclause) and code on the PARENT context type.
- **ONE pass.** `Compiler/Validation/ClosedFormatPass.cs`, a sibling of `DeclinedFacilityPass` run from
  `BinderDriver`. A parse-tree walk rather than a binder hook, and here that is load-bearing: the §2023:13.16.2
  refusal used to live in `DataBinder.BindEntry`, which the level-66 and level-88 paths return before, so
  `88 CN WIBBLE VALUE 1.` dropped the word in silence — measured on the pre-change build, where only
  COBOL1747 fired. Four of the other formats bind nothing at all by construction.
- **THE COMPUTER-NAME SLOT (kb/Work PB5920).** A run that opens right after the header of a SOURCE-COMPUTER or
  OBJECT-COMPUTER paragraph that wrote no name is the computer-name written as something that is none (a literal or a number: a
  computer-name is a system-name, a COBOL word, §1985:VI.4.3.3 SR1, §1985:VI.4.4.3 SR1, §2023:8.3.2.3.1). The grammar meets it as the
  next configuration paragraph after SOURCE-COMPUTER (COBOL1971's row) and as the first clause of OBJECT-COMPUTER (COBOL1970's),
  so neither row's sentence is true of what the user wrote. `ClosedFormats.ComputerNameSlotOf` is the ONE reading of the slot and
  `ClosedFormatPass.Refuse` reports COBOL7654 instead, at every edition. A RESERVED word in the slot (`OBJECT-COMPUTER. GLOBAL.`) is
  met by the parse layer's own site and keeps the row's wording.
- **ONE drift guard.** `ClosedFormatDriftTests` reads the generated parser's ATN (the word run's pieces are called
  only by the two forms; each list writes the form its follow set calls for — the data form exactly where INTEGERLIT
  may begin what follows the list's period, derived from the ATN, not listed; `numericLiteralCore`'s shapes are
  split exactly once between the run's opening and `residueInteger`) AND reflects over it (every context type
  carrying an accessor of either form has a table row, and every row is still carried), so adding a closed format is
  the error production plus a table row, the form is checked, and forgetting the row fails the build.
- **The parse-time half — a RESERVED word at the production's position (kb/Work PB2533).** The word run
  never begins at a reserved word, and must not: a run that could open with a reserved word would compete with every named alternative
  of its list (a malformed `SD SF RECORD.` would be read as a foreign word) and, in the paragraph lists, with the
  headers that follow them. So `SD SF GLOBAL.` never entered the production and drew a bare `COBOL0307`, reported
  wherever the parse finally failed (`SPECIAL-NAMES. GLOBAL.` failed in `compilationUnit`). `CobolErrorStrategy`
  closes it without touching the grammar. Its `Sync` override, at an ATN state whose closure reaches a call of
  `unrecognizedClause` (a per-state flag computed once), refuses a reserved word that is outside the full-context
  LL(1) set — so the parse fails at that token whatever follows, and no legal program is affected — instead of
  letting the base strategy exit a list that may end; its 0g hint, read at every report, re-runs the parser from
  its state and real invocation stack to the offending token (re-taking the tokens a failed adaptive prediction
  looked past) on ANTLR's OWN full-context simulator (`ResimulationWalk`, a `ParserATNSimulator` subclass: the runtime's
  `Closure`, its graph-structured `PredictionContext` stacks and its merge, kb/Work PB3489 — a closure of the
  compiler's own with one call stack per path multiplied with each nested argument list and hung on a syntax error
  three FUNCTION calls deep) and, if a configuration there holds the production's call on its stack, names the list
  rule's format through `ClosedFormats.ByRuleIndex`. The failed prediction's `DeadEndConfigs` cannot serve: SLL
  prediction follows a rule's end to every caller (a wildcard outer context). `ResimulationWalkNestingTests` holds it by the
  compiling thread's allocation per nesting level, measured warm (the parse fills the parser's process-wide shared DFA
  cache, so a cold compile's bytes depend on what ran before; never a clock; a configuration count cannot see the
  stacks, because ANTLR merges configurations per state).
  The INNERMOST open list wins (`SPECIAL-NAMES. GLOBAL.` is the paragraph's, not the configuration section's).
  The code and sentence are the pass's own (`ClosedFormat.Diagnostic`, `ClosedFormat.Refusal`, one wording for
  both sites). Two exclusions keep the arm from claiming a structure error: a word that may begin what FOLLOWS the
  list's separator period (a missing period before `PROCEDURE DIVISION`) and a word that OPENS a division, section
  or paragraph header (the first token of a rule followed, within it, by a period, SECTION or DIVISION, read from
  the ATN: `I-O-CONTROL.` before `FILE-CONTROL.`). `ClosedFormatDriftTests` holds every rule that calls the
  production to a `ByRuleIndex` entry; `ClosedFormatReservedWordTests` pins each format and the three controls.
  Two more positions (kb/Work PB3370). INSIDE the production the residue continues: at a Sync in the word run itself
  (`SOURCE-COMPUTER. XYZ WIBBLE GLOBAL.`, where the paragraph has no list loop of its own to Sync once the run ends)
  the 0g walk names the list whose call of the production the parser is still in, a frame of the parser's own
  stack. And AFTER an optional computer-name the prediction itself had to commit: `SOURCE-COMPUTER. XYZ GLOBAL.`
  reads XYZ as the computer-name or as an unrecognized configuration paragraph, both fail at GLOBAL, and ANTLR's
  error-time choice (`GetSynValidOrSemInvalidAltThatFinishedDecisionEntryRule`: the lowest alternative that has
  already left the decision's rule) took the configuration section's, the only one past the rule's end while the
  paragraph's second period was required. The SOURCE-COMPUTER and OBJECT-COMPUTER rules therefore superset-parse
  that period (`DOT?`, the punctuation half below), the name's alternative leaves the rule too, and it wins.
  **The entry-name slot (kb/Work PB4604).** One position is both a clause position and a NAME position: the first word
  after a data description entry's level-number (`dataDescriptionEntry : levelNumber (dataName)? dataDescriptionBody`,
  ISO §2023:13.16.3 SR4: the entry-name clause immediately follows the level-number, and without it the entry is a filler).
  `OffendingPosition.EntryNameIsDue` asks it of the parse (`ClosedFormats.EntryAwaitingItsName`: the entry holds no
  data-name, and the word before the offending token is its level-number). A reserved word there that §2023:8.9 reserves at
  the edition (`CobolParserCoreBase.ReservedUserWordViolation(token, atAName: true)`, which takes EVERY keyword, where
  elsewhere it takes a verb or a gated word) or that the §2023:4.2.10 register reserves for an extension
  (`ExtensionReservedWord`) is §2023:8.3.2.1 SR1's violation, a name written: `ClosedFormatResidue` returns null for it
  (so neither hint 0g nor the `ReservedWordUse` exclusion fires), the report is COBOL0901, and an extension word draws
  its COBOL0313 sentence (`ExtensionReservationSentence`, shared with the JSON/XML hint). The word after a name or a
  clause is a clause position alone and keeps COBOL1941. Pinned by `ClosedFormatReservedWordTests`
  (`ReservedWordAtTheEntryNameSlot_NamesTheReservation`) and the `pb4604-*` conformance cases.
  **A reserved word that BEGINS a clause, written as the name (kb/Work PB382).** The slot is optional, so a word that begins a
  clause is read as that clause, and the fault falls after it: `01 CLASS PIC X.` parsed as the 2023 CLASS clause and died at
  PIC, where a class-name was due (COBOL5506), and at 85, which has no CLASS clause, the word was never named. The question
  is asked after the fact, as `ReservedProcedureName` asks it of a procedure-name: `CobolParserCoreBase.ReservedEntryName`
  takes the entry that wrote no name around the error, the keyword after its level-number (any keyword reserved at the
  edition), and re-reads the entry to its period with that word retyped `IDENTIFIER`; where the entry then reads whole, the
  report is the word's COBOL0901 at the word, and the rest of the entry is the misreading's orphaned tail. A genuine fault
  elsewhere fails the re-read and keeps its own report; a word whose clause reading parses the entry whole is the clause of
  an unnamed entry (`01 DISPLAY PIC X.` accepted, `01 BINARY PIC X.` the binder's COBOL0881), the conforming reading.
  `ReservedEntryNameDriftTests` sweeps the generated reserved-word table at all four editions.
  Two more readings of the slot (kb/Work PB4645, PB4646). A dangling level-number whose next line begins what
  follows the entry (`01` then `LINKAGE SECTION.`) is the entry's missing period, not a reserved word written as its
  name: `OffendingPosition.EntryNameIsDue` is false when a period, the word and the one after it read on from the slot
  (`PeriodIsMissingBeforeTheEntrySlot`, over the position's own `ResimulationWalk`), so `ReservedWordUse` stands down
  and hint 14 reports COBOL0307, as `ClosedFormatResidue` already does for a header word; two tokens, because
  `01 LINKAGE PIC X.` is no header and keeps COBOL0901. And the refusal of a word AFTER the name names the entry even
  when the prediction failed ahead of the parser, before the data-name was attached to the entry's context
  (`01 W-A MOVE.`): `OffendingPosition.OwnerName` falls back to the word written after the level-number when it is
  a token only the data-name rule begins (`ParserGrammarFacts.EntryNameOnlyWords`: FIRST(dataName) less the clause starts,
  the error production's opening not counted) and the parser has not passed it. Pinned by
  `ClosedFormatReservedWordTests` (`DanglingLevelNumberBeforeASectionHeader_IsTheMissingPeriod`,
  `ReservedWordAfterANameOrAClause_IsStillNotAClause`) and the `pb4645-*`/`pb4646-*` conformance cases.
  **A header is never a name and a clause (kb/Work PB4706).** SECTION and DIVISION close a section or division header
  (`CobolParserCoreBase.ClosesAHeader`), and no format follows a data-name with either
  (`ReadingParsesFollowDriftTests` pins it on FOLLOW(dataName)). So: `dataName`'s `reservedGatedWord` alternative carries
  `noHeaderWrittenHere()`, and `01 LOCAL-STORAGE SECTION.` stops at the word rather than naming an entry after it;
  `OffendingPosition.WritesAHeader` keeps `ClosedFormatResidue` from reading the two words as a clause (`01 A` then
  `MAIN SECTION.` is a plain COBOL0001 at SECTION, as `MAIN SECTION.` after a complete entry is at MAIN) and keeps
  `EntryNameIsDue` from reading the first as a name (`01 FILE SECTION.`, COBOL0001 at FILE). Hint 14 and the slot ask one
  question, `OffendingPosition.PeriodIsMissingBeforeTheEntrySlot`: a period, the word and the one after it read on
  (`01 LINKAGE SECTION FOO.` is COBOL0307 at LINKAGE, and FOO is the next report). A sentence's reading ends at the header's
  closing word wherever the question is asked (`SentenceTypesFrom`), so `01 A PIC X` then `LINKAGE SECTION FOO.` is the
  same report, and `ReservedWordUse` stands down for a header keyword a period lets follow
  (`01 A PIC X` then `LOCAL-STORAGE SECTION.` at 2002 and later). Pinned by
  `ClosedFormatReservedWordTests.AHeaderAfterALevelNumber_IsNeverANameAndAClause` and the `pb4706-*` conformance cases.
  **The slot at every level-number entry (kb/Work PB4788).** Four entries print `level-number [name] …` (the data
  description, screen description, report group description and constant entries: `ClosedFormats.LevelNumberEntryRules`,
  held to the grammar by `ClosedFormatDriftTests`). The parser's context finds the nameless entry by type
  (`ClosedFormats.EntryAwaitingItsName`), but a section's entry loop (`screenSection`, `reportDescriptionEntry`) fails
  its prediction at the header's first word with the parser still BEFORE the level-number, so no entry context exists.
  `OffendingPosition.FollowsALevelNumber` then reads the slot from the walk: the word before the token is an integer
  the parser has not passed, and an entry of the list is open in the walk (`OpenRuleNames`). Hint 0i (the kinds
  "expected" refusal, COBOL5506) stands down at a slot that yields (`EntrySlotYields`): a header word there is no kind
  expected. `SCREEN SECTION.` then `01 LINKAGE SECTION.` is the plain COBOL0001 that `01 FILE SECTION.` is in the
  working-storage section (the header is out of order, §2023:13.2.1, so no period lets it follow), and `01 PROCEDURE
  DIVISION.` is COBOL0307. Pinned by `ClosedFormatReservedWordTests.AnOutOfOrderHeaderAfterADanglingLevelNumber_IsNoKindExpected`
  and the `pb4788-*` conformance case.
  **The name predicate past a loop's level-number, and one wording (kb/Work PB4818).** Adaptive prediction evaluates a
  predicate only at the left edge of its decision. `reportDescriptionEntry`'s loop decides between its entry kinds before the
  level-number, so `noHeaderWrittenHere()` reads as true there, both kinds' `dataName` admit a gated word, and `RD R.` then
  `01 SCREEN SECTION.` dies at SECTION with the parser before the level-number. `CobolErrorStrategy.HeaderAnEntryLoopReadAsAName`
  moves that report to the header's first word, where the predicate would have stopped the parse, and from there every
  question is the data entry's: COBOL0307 where §2023:13.2.1 lets the header follow, COBOL0001 where it does not, and the free word
  of `NoteGatedOffender` at 85, which re-parses with the word as a name and reports at SECTION. ANTLR's kind of error
  is the grammar's shape, so `Report` words every slot that yields (`EntrySlotYields`) as `unexpected 'WORD'`, whichever
  decision met the word. Pinned by `ClosedFormatReservedWordTests.AHeaderAfterAReportGroupsLevelNumber_IsReportedAtTheDataEntrysWord`
  and the `pb4818-*` conformance cases.
- **The production's token set — the run holds every literal but the reserved words; a reserved word never opens
  it, and the data division's form holds no literal that begins with an unsigned integer (kb/Work PB3373,
  PB3390).** `unrecognizedClause : (residueOpening | residueInteger) (residueItem | residueInteger)*` and
  `unrecognizedDataClause : residueOpening residueItem*`. The opening is `IDENTIFIER | residueLiteral |
  {tokensAreContiguous(2)}? COMMA INTEGERLIT | (PLUS | MINUS) numericLiteralCore`; an item is `residueOpening |
  AMPERSAND concatOperand`; `residueInteger` is the integer and the integer-led comma decimal.
  `residueLiteral` is every one-token literal except the unsigned integer (`ClosedFormatDriftTests` derives that set
  from `quotedLiteral` and `numericLiteralCore` in the generated parser), and `ClosedFormatPass` quotes the
  opening (the first item of either form) as written, word or whole literal. Opening at a word only, the run left `SOURCE-COMPUTER. XYZ "LIT".` ONE viable parse, the name-less
  paragraph followed by the configuration paragraph `XYZ "LIT"`, so XYZ was the refused word; with the literal
  admitted the name's reading is viable too and the ambiguity resolves to it (the lower alternative). No closed
  list's alternative, and nothing that follows a list, begins with an opening literal, so the only new ambiguities
  are a clause's own literal list against "the clause ends, a run begins", which resolve to the clause (loop
  continuation is the lower alternative); `pb3373_literal_lists_beside_the_residue` runs them, and
  `pb3390_integer_lists_beside_the_residue` the integer lists (SYMBOLIC CHARACTERS `ARE 2 4`, `RESERVE 2 AREAS`,
  the '85 `MEMORY SIZE` and `SEGMENT-LIMIT 50`). The same holds for a
  sign-led opening after a clause that takes words (`SPECIAL-NAMES. FOO BAR -1.` reads `FOO BAR` as the
  implementor-name clause, and `-1` is the run). The general form opens and continues at an unsigned integer and at
  both comma decimals (kb/Work PB3390): `SOURCE-COMPUTER. XYZ 12.`, `OBJECT-COMPUTER. XYZ 12.` and `XYZ ,5.` read XYZ
  as the computer-name and refuse the literal, where the run that could not hold it left the name-less reading alone;
  and `FOO 12` is one run, quoted by its opening (a word a text-predicated clause refuses where the run cannot
  continue is the next bullet's, kb/Work PB3391). The data form
  holds none of the INTEGERLIT-led shapes: an unsigned integer there may be the next entry's level-number after a
  forgotten period (`01 X PIC X FOO` then `05 Y PIC X.` is the missing period at 05, where it used to be the one run
  `FOO 05 Y` and a false COBOL2423 for Y's PICTURE), and even the comma decimal `1,5`, which is no level-number,
  cannot be admitted, because a predicated alternative that is the only one viable at its first token throws
  NoViableAlt at that token when its predicate fails (`05 Y` would draw one). The parse layer refuses `1,5` instead:
  the 0g arm's after-period exclusion spares a token that heads a longer literal
  (`CobolParserCoreBase.NumericLiteralWidth`, the one reading of a literal's extent, shared with
  `numericLiteralIsLeftOperand`), and the refusal quotes the literal whole. The tail is the `literal` rule
  less its reserved words: a figurative constant (and NULL) is a reserved word, and in the run it read
  `OBJECT-COMPUTER. XYZ ZERO.` as the run `XYZ ZERO`; every other literal shape stays, so a sign-led numeric
  literal, a DECIMAL-POINT IS COMMA literal and a concatenation (whose `&` continues the run) never end the run at a
  bare parse error with a false missing-period hint (`01 A PIC X FOO -1.`, `FOO "A" & "B"`). No FIRST set of the
  run holds a reserved word, so the 0g arm still names each. `LiteralScreen` screens the opening's sign as it
  screens `signedNumericLiteral`'s (COBOL2155 for `- 1`). The leading-comma decimal (`,5`) is written in the
  opening itself (`numericLiteralCore`'s predicated alternative, copied because that rule also holds the unsigned
  integer; the drift guard holds the split), so it opens either form's run.
- **A word refused by a text-predicated clause — the prediction fails AT the production's own opening (kb/Work
  PB3391).** Several clauses of a closed list are recognized by the TEXT of their word, through a left-edge
  predicate: OBJECT-COMPUTER's '85 `SEGMENT-LIMIT IS? integer` and `MEMORY SIZE …` and its CHARACTER CLASSIFICATION
  clause, the SPECIAL-NAMES LOCALE clause, the PICTURE clause's LOCALE phrase before the data description entry's
  list resumes. Where the run cannot continue at the reserved word such a clause takes next (`OBJECT-COMPUTER. XYZ
  FOO IS 12.`: the run FOO ends at IS; `01 X PIC X FOO SIZE 3.`; `SPECIAL-NAMES. FOO BAR IS "x".`), the predicated
  clause is the decision's sole SLL survivor, and ANTLR evaluates an accept state's predicates and throws NoViableAlt
  at the decision's start token when none holds. The run cannot take the reserved word (no FIRST set of the run holds
  one), so the error strategy owns the case: a NoViableAlt whose start token IS its offending token
  (`IsPredictionFailedAt`) makes `ClosedFormatResidue` admit an IDENTIFIER too (`predictionFailedAt`), the 0g hint
  names it in the innermost open list's format (inside the run, the run's own list: `XYZ FOO BAR IS 12.` names
  BAR), and the after-period exclusion is skipped for it, because the decision's own lookahead already tried every
  path out of the list. `Recover` then consumes the refused token and the rest of the run up to a token of the
  recovery set that no run of the production's form there holds (`ResidueRunTokens(production)`, the FIRST sets of
  the run pieces that form calls, so the data form's set leaves out the unsigned integer that may be the next
  entry's level-number, kb/Work PB3390; `ClosedFormatResidue` returns the form with the format): the base
  recovery stopped AT the word, an IDENTIFIER being in nearly every recovery set, and an enclosing list refused the
  next token a second time against its own format ("'IS' is not a paragraph of the CONFIGURATION SECTION"). The
  same recovery serves a RESERVED word the arm names at a failed prediction (`OBJECT-COMPUTER. XYZ CHARACTER FOO IS
  X.`). A word the predicate ACCEPTS keeps its clause: `SEGMENT-LIMIT IS.` fails inside the clause and is never
  called foreign. `ClosedFormatReservedWordTests.PredicateRefusedWord` pins each shape as the one diagnostic.
- **A token of a kind the position does not take, inside a clause or statement — what the parse EXPECTS there, named
  (kb/Work PB3428, PB3861; hint 0i, COBOL5506).** A text predicate INSIDE a clause the parse has entered refuses a
  word the expected set cannot show (`MEMORY SIZE 12 FOO`: the unit is `CHARACTERS | {memoryUnitAhead()}?
  IDENTIFIER`, so the set holds the IDENTIFIER the predicate guards and FOO looks taken), an omitted operand leaves
  only the operand's tokens (`SEGMENT-LIMIT IS .`), and a literal of the wrong category stands where other literals
  are taken (`SET IX TO "A"`); each drew the bare COBOL0001. Two pieces close it, neither a table. (1) **A walk whose
  every closure evaluates its predicates** (`ResimulationWalk.AdmittedAt`): the same simulation as
  the 0g walk, re-run from the parser's state (or, carried forward, from the start of the construct closed early)
  with `collectPredicates` on, each closure's predicates evaluated at the token it precedes, as ANTLR's full-context
  prediction evaluates a decision's (`PredTransition` seeks the input to `startIndex`). The blind walk kept paths a
  predicate cuts: past SEGMENT-LIMIT the CHARACTER CLASSIFICATION clause's path stayed open and the period seemed to
  take a locale-name. (2) **The words a predicate tests, read by running it**: the walk's `EvalSemanticContext`
  evaluates each predicate through `CobolParserCoreBase.EvaluateTestingWords`, which records every word the one
  `Word` funnel compares against the token, and a predicate that refuses with no word matching contributes its words
  (a negated predicate, or MEMORY without SIZE, matched a word and contributes none). `AdmittedKinds` names the
  result in the standard's terms (keywords and context words, the §2023:8.3.3.1 literal categories through
  `LiteralTokens.CategoryOf`, literal families read from the grammar's literal rules, figurative constants) in three
  shapes: a CLOSED position (no user-defined word, period, end of input or statement start — a statement start is
  every statement's opening word expected, `AdmittedKinds.BeginsAStatement`, never one verb another clause shares:
  DISPLAY is a USAGE keyword, so `USAGE 5` is closed and names the usages, kb/Work PB4201) names everything; a
  literal at an open position that takes an operand names the literal categories taken, or none; a user-defined word
  where only literals are taken says both. **A position where a statement may begin (kb/Work PB4224)** is a
  statement position (`Named.Statement`), and a literal (a figurative constant included, `ALL literal-1` too) or a
  user-defined word written there draws COBOL5506 saying that a statement may begin there and that a statement begins
  with the first word of its statement name (§2023:14.5.3.1, the names Table 12's, §2023:14.5.1), which the token is not. The
  sentence lists NO expected word: a statement position that directly follows an operand (`IF W-N = 1 5`,
  `EVALUATE … WHEN 1 5`) also takes what would lengthen it (AND, OR, an operator, THRU), which the parser has left
  behind once the condition or selection object is complete, so its admitted set holds the statements and not the
  operators and a list would state a false "expected" (review R1-1). **A noise word is no alternative (kb/Work PB4225):** the optional word of §2023:8.3.2.4.3 is the one
  whose presence leaves the parse admitting exactly what it admitted without it, and `AdmittedKinds` leaves it out of
  the list (`USAGE 5` expects the usages, not IS). The test is the parse's own (`ResimulationWalk.WordChangesNothing`:
  one step of the walk over the word must expose the admitted set minus the word itself), so no word is kept on a
  list: a word that matters changes what may follow it and stays named (the WHEN of an EVALUATE selection, after which
  a new selection object is expected). An open position that
  takes a period yields to the missing-period reading
  where a period would let the sentence or entry starting at the token follow (`01 W-X PIC X` then `05 W-Y`). The
  sentence says "expected", the parser's word: the grammar parses a superset of each format wherever a later check
  names the departure (INSPECT tallying FIRST/TRAILING for COBOL2269). **The keywords are the compile edition's own
  (kb/Work PB4174):** the parse holds a later edition's words at every edition, so `AdmittedKinds.Refusal` takes a
  `theEditionPrints` test, `CobolParserCoreBase.PrintsKeyword`, and names a keyword unless a table shows a LATER
  edition introduced it (`ReservedWords.AdmitsAsKeyword`: the §2023:8.9 flags, or a §2023:8.10 row's `Introduced` edition; §2023:8.3.2.1
  1: a word not yet reserved or listed is a user-defined word) — `(1 + 2.` expects B-AND, B-OR and B-XOR from 2002 and
  the shift operators from 2023, none at 85, and `ROUNDED MODE IS FOO` names the eight mode names from 2014 only. **So
  is the user-defined word (kb/Work PB4435):** where every configuration that takes one takes it in a position a format
  specifies a literal (`integerOperand`, `valueTableSubscript`; `ResimulationWalk.EveryWordStandsForALiteral`, read into
  `Admitted.WordsStandForLiterals`), the word is a constant-name (§2023:13.10.3 SR2), and `CobolParserCoreBase.PrintsConstantName`
  says whether the edition has one (constant-entry-2002): `OCCURS 0 TO TIMES` expects "an integer literal" at 85 and "a
  user-defined word or an integer literal" from 2002. The binder's refusal of a word there (COBOL1547,
  `ConstantEntryBinder.ConstantIntegerOperand`, the PICTURE repetition count) says the same by edition. An
  older edition's dropped word and a `keywordWhereFree` word (generated into `CobolLexerWordSet.IsKeywordWhereFree` by
  `gen-cobol-words.ps1`) are named whatever the table says. A §2023:8.10 word's `Introduced` edition is generated
  (`gen-reserved-words.ps1` step 7c) from the 2002 list (`tests/version-matrix/context-sensitive-words-2002.json`) and
  Annex E.3.3 item 13, and held to that derivation by `ContextSensitiveWordsDriftTests` (CONFORMANCE.md D-EXPECT). The
  arm stands after 0h and behind `HasStructuralHint`, so a residue, an empty block or a statement that ended keeps its
  own code; it replaced the two guesses that named a kind in two shapes (COBOL0308 "a data-name is expected here",
  COBOL0309 its converse). `WrittenKindRefusalTests` pins the shapes and the controls.
- **The other half of a closed format — an element printed ONCE, written twice (kb/Work PB917).** A bracket with no
  ellipsis permits its element at most once (§2023:5.2.6.2, §2023:5.2.7), and the grammar writes only the order licence
  (`clause*`). `Frontend/Cst/ClauseCardinality.cs` (`ClauseCardinalities.ByClauseContext`) keys the clause lists whose
  figures were read for ellipses — the §2023:13.16.2 data description entry, the §2023:13.15.2 report group description entry,
  the §2023:13.4.5.2 file description entry, the §2023:13.4.6.2 SD entry, the §2023:12.4.5.1 file control entry and the
  §2023:12.3.7.2 SPECIAL-NAMES paragraph — and classifies each grammar alternative of the list as once-only, as an element
  that DOES repeat (`ClauseFigure.Repeatable`: the file control entry's ALTERNATE RECORD KEY and collating-sequence
  clauses, the declined validation clauses, the SPECIAL-NAMES clauses with an ellipsis) or as no element of the figure
  at all (`ClauseFigure.NotInFigure`: an error production, another edition's clause or paragraph, which that edition's
  gate refuses; kb/Work PB5171); `ClosedFormatPass.OnRule` counts every clause list's
  elements against it and reports COBOL2423 through the one `UnrepeatedElements` reader the RD entry already uses (a row whose figure sits in choice indicators, `ClauseFigure.ChoiceIndicators`, reports COBOL2104 through `ChoiceIndicators.AtMostOnce` instead: one rule, one code).
  `ClauseCardinalityDriftTests` makes the table total: every closed format is a row or a reviewed exemption
  (I-O-CONTROL repeats its elements, SOURCE-COMPUTER holds one), so a new
  closed format cannot arrive without its figure being read for ellipses.
- **And the ORDER half (kb/Work PB1508).** §2023:5.2.1: the elements of a general format "shall be written in the
  compilation group in the sequence given in the general format, unless otherwise specified by the rules of that
  format". Every row DECIDES its order through `ClauseFigure.Sequence`: null where a syntax rule frees it (§2023:13.16.3 SR4,
  §2023:13.15.3 SR2, §2023:13.4.5.3 SR2, §2023:12.4.5.2 SR1) or where the order is an open analysis (the 2002+ SPECIAL-NAMES
  paragraph, kb/Work PB1578), else every element of the figure in printed sequence, a repeatable one ranked like a
  once-only one (kb/Work PB5171) — the §2023:11.9.2 OPTIONS
  paragraph's seven clauses (its rule was an order-free `optionsClause+` folded last-wins, so a reordered or repeated
  clause compiled clean), the §2023:12.3.2 CONFIGURATION SECTION's four paragraphs and the §2023:11.2.1 identification
  division's OPTIONS paragraph (a second one was never read). `ClosedFormatPass` reports an element written after one
  the figure prints later as COBOL2987, at the misplaced element; a repeat stays COBOL2423, whose message no
  longer grants an order licence to a fixed-sequence list. The grammar keeps the order-free superset (a named
  diagnostic, never a raw COBOL0307 at the second clause), and `ClauseCardinalityDriftTests` requires a sequence to rank
  exactly its list's alternatives outside `NotInFigure`, so a clause added to such a list cannot arrive unranked. A list an
  EARLIER edition printed differently carries that figure as well (`ClauseList.Earlier`, kb/Work PB2532), and the pass
  screens the figure of the targeted edition (`ClauseList.At`): below 2002 the identification division is the COBOL-85
  figure, which ranks AUTHOR, INSTALLATION, DATE-WRITTEN, DATE-COMPILED and SECURITY once each in that sequence
  (the X3.23-1985 Identification Division format, §1985:VI.3.2.1.1; `docs/VERSION_CHANGE_REFERENCE.md` row 7.10)
  and leaves OPTIONS (a 2002 introduction) and REMARKS (the COBOL-74 carryover) uncounted; from 2002 the §2023:11.2.1
  figure ranks OPTIONS alone and the removed comment paragraphs are the removal gate's. A diagnostic names the
  format by its edition's own subclause (`ClauseList.Format`, a `GeneralFormat`: `ISO §2023:11.2.1` from 2002,
  `§1985:VI.3.2.1` at 85), and the drift test holds every figure of the chain to the row's obligations. **One general
  format, one name (kb/Work PB6452).** `Frontend/Cst/GeneralFormat.cs` holds each closed general format once: its 2023
  subclause, the 1985 subclauses that print it (one per I-O module where each module prints its own), its subject, its
  noun ("clause" or "paragraph") and its format label, and the one citation `CitationIn(edition)`. The three tables
  that screen a closed format (`ClauseCardinalities` for counts and order, `ClosedFormats` for the words it does not
  print, `ParagraphPeriods` for its periods) reference it and keep only their own deltas, so a repeated clause, an
  unrecognized one and a misplaced period of the same entry cite the same subclause; its private constructor keeps
  every format in `GeneralFormat.All`, and `GeneralFormatDriftTests` holds every row to that list and each shared key
  to one format. **The OBJECT-COMPUTER paragraph is a row of this table (kb/Work
  PB3133), and the table is the ONE reader of its counts** — the binder used to count PROGRAM COLLATING SEQUENCE and
  CHARACTER CLASSIFICATION itself (COBOL1652, deleted) while `ClauseCardinalityDriftTests` exempted the list, so the
  1985 figure's cardinality and order had no reader at all. From 2002 the §2023:12.3.6.2 figure encloses the two clauses in
  choice indicators within brackets (rendered from the printed page): §2023:5.2.6.4 admits each alternative at most once, in
  any order (`Sequence` null), and a repeat is COBOL2104 (`ClauseFigure.ChoiceIndicators`: ClosedFormatPass reports it through `ChoiceIndicators.AtMostOnce`, the one reader of §2023:5.2.6.4, never as a bracket without an ellipsis). Below 2002 the COBOL-85 figure ranks MEMORY SIZE,
  PROGRAM COLLATING SEQUENCE and SEGMENT-LIMIT once each in that sequence (quoted: §1985:VI.4.4.2 and the composite
  language skeleton of Section V print each clause in its own bracket with no ellipsis, VCR row 7.7); CHARACTER CLASSIFICATION (a 2002 introduction) and
  the 1985 clauses at 2002+ are the removal and introduction gates', so each figure leaves them uncounted. The OPTIONS
  paragraph's independent `[.]` is its own grammar alternative: `OPTIONS DOT (optionsClause+ DOT | DOT)?` is §2023:11.9.2's
  bracket plus §2023:11.9.3 SR1 (a period is required once a clause is written), so `OPTIONS. .` is accepted.
  **The SPECIAL-NAMES paragraph is a row too (kb/Work PB5171).** From 2002 the §2023:12.3.7.2 figure (rendered, PDF
  p320) prints CRT STATUS, CURSOR, DECIMAL-POINT and ORDER TABLE without an ellipsis, each once, and every other clause
  with one; §2002:12.2.6.1 and §2014:12.3.6.1 put the ellipses on the same clauses; the ORDER is left free pending kb/Work
  PB1578. Below 2002 the COBOL-85 figure (§1985:VI.4.5.2) ranks the implementor-name entries, ALPHABET, SYMBOLIC
  CHARACTERS, CLASS, CURRENCY SIGN and DECIMAL-POINT in that sequence (§1985:IV.2.1), the first four repeatable and the
  last two once each; the 2002 clauses are no element of it. A second CURRENCY SIGN at 85 or DECIMAL-POINT at any
  edition is COBOL2423, a clause written after one the 1985 figure prints later COBOL2987.
- **Its second error production — a KNOWN phrase in the WRONG position.** `misplacedSpecialNamesForPhrase`
  (kb/Work PB977) parses a SPECIAL-NAMES `FOR {ALPHANUMERIC | NATIONAL}` phrase written AFTER the definition of an
  ALPHABET, CLASS or SYMBOLIC CHARACTERS clause — a position §2023:12.3.7.2 never prints and no dialect owns — so
  `ClosedFormatPass.OnMisplacedSpecialNamesForPhrase` refuses it by name (COBOL2315) at every edition, one
  visitor for the three clauses. It replaced two opposite answers to one spelling: the ALPHABET postfix was an
  accepted "historical superset", the CLASS postfix a bare `COBOL0001: unexpected 'FOR'`. The binders read it only
  to recover the intended class (`SpecialNamesBinder.ForPhraseIsNational`).
- **Its punctuation half — a paragraph's separator periods (kb/Work PB2727).** §2023:12.4.6.2 (I-O-CONTROL), §2023:12.3.7.2
  (SPECIAL-NAMES) and §2023:12.3.8.2 (REPOSITORY) print ONE separator period after the paragraph's entries — §2023:12.4.6.2 a
  second only around the APPLY COMMIT clause, a sentence of its own — and §2023:5.2.1 binds "the words, phrases, clauses,
  punctuation, and operands in each general format". The three rules keep a PUNCTUATION SUPERSET, `(entry DOT?)*`
  written on the paragraph rule itself (SPECIAL-NAMES' periods moved up out of `specialNameEntry`), so the periods are
  the paragraph's own children; `Frontend/Cst/ParagraphPeriods.cs` is the one table of such paragraphs and splits a
  paragraph into its sentences, and `ClosedFormatPass` refuses a period that splits a sentence (COBOL3407, at the
  period) and a paragraph ending without its period (COBOL3408, at the last entry), at every edition. It replaced a
  silent "compilers commonly tolerate a period after each" acceptance no dialect register listed.
  `ParagraphPeriodDriftTests` holds every grammar rule that writes `DOT?` to a row, in both directions. The
  SOURCE-COMPUTER and OBJECT-COMPUTER paragraphs (§2023:12.3.5.2, §2023:12.3.6.2) carry the superset for the parse-time reason
  above (kb/Work PB3370): their second period goes only when nothing follows the header (§2023:12.3.5.3 SR1, §2023:12.3.6.3
  SR4), which `ParagraphPeriods.Sentences` reads as a paragraph with no sentence; otherwise its absence is
  COBOL3408 at the name or clause, where it was a bare COBOL0307 at the next header. A superset-parsed period
  recovers like a required one: `CobolErrorStrategy.Sync` deletes a token no path can take (outside the full-context
  LL(1) set) when a period follows it and the rule could take a period next, the single-token deletion ANTLR applies
  only at a required token's match. Without it `OBJECT-COMPUTER. XYZ ) .` ended the paragraph at ')', and the
  recovery several rules up swallowed the next paragraphs' diagnostics. A header word (the same ATN-read set the
  closed-format arm excludes) is never deleted: followed by its own period it opens the next paragraph, written out
  of order or after this one's missing period (`SPECIAL-NAMES. DECIMAL-POINT IS COMMA` then `FILE-CONTROL.`), and
  deleting it poured that paragraph's entries into this format as false COBOL1970/1971 refusals.
  `ClosedFormatReservedWordTests` pins it once per `ParagraphPeriods` row and fails when a row has no case.
- **A closed UNION of formats — the file description entry (kb/Work PB1238).** `fileDescriptionClause` is the
  union of §2023:13.4.5.2's three formats, and §2023:13.4.5.3 SR5/SR7/SR8 bind each entry to exactly ONE of them. Which one
  is decided once, in `Compiler/Binding/FileDescriptionFormats.cs` (`Of`: a relative or indexed file is Format 2;
  otherwise a REPORT clause anywhere in the entry makes it Format 3; else Format 1), and the same file's table
  keys each alternative's context type to the formats that print it, in the edition's text (`FormatsIn`: a row's
  `Formats1985` where ANSI X3.23-1985's entries differ, as its report-file entry, §1985:XIII.3.2.2, prints no DATA RECORDS
  clause; kb/Work PB6027). `FileControlBinder.FileDescriptionClauseAdmitted`
  refuses a clause its entry's format does not contain (COBOL2604) and does not bind it; the same table
  carries the five FILE CONTROL ENTRY clauses the grammar superset-parses in the FD position (ORGANIZATION,
  ACCESS MODE, RECORD KEY, ALTERNATE RECORD KEY, FILE STATUS) with no admitting format and a home entry, so they
  are refused BY NAME with "write it in the SELECT entry" instead of a token error — they used to parse and be
  silently dropped. §2023:13.4.5.3 SR4 (LINE SEQUENTIAL: no BLOCK CONTAINS, no RECORD CONTAINS; the VARYING arm stays
  legal) is asked in the same method (COBOL2605). `FileDescriptionFormatDriftTests` reflects over the generated
  parser so a new alternative cannot land without a row.

**The ordering a fixer owes, and why.** Audit the format from the RENDERED printed page first, model what the
grammar is missing, and only THEN close the list. Doing (3) before (1) and (2) rejects legal source that is
silently accepted today, which is strictly worse than the defect — the ALIGNED trap of PB487 in reverse. Each
site's rendered clause list, with its PDF page and printed folio, is recorded in a comment above its alternative
list in the `.g4`, and `conformance-suite/cases/11.2-Identification-division-structure/pb829_closed_formats_legal.cob` writes a LEGAL clause in every
newly-closed format as the standing witness that the rendering was right.

**What is NOT this mechanism, and is deliberately still open.**

- **The COMMENT-ENTRY sink is correct.** `commentEntry` (`~DOT+`, the one body of the six identification comment
  paragraphs) is also an unbounded token run, and a comment-entry is arbitrary text by definition — which is
  why ISO/IEC 1989:2023 defines no syntax for one anywhere.
  A sink over a COMMENT-ENTRY is right; a sink over a CLAUSE or PARAGRAPH LIST is the defect.
- **A `~DOT` sink is the same defect as a `genericClause` site** when it sits over a clause list. The computer
  paragraphs' `computerAttributes` was one — kept for the deleted '85 clauses (MEMORY SIZE, SEGMENT-LIMIT, WITH
  DEBUGGING MODE) and never gated, so `SOURCE-COMPUTER. IBM-370 WIBBLE WOBBLE.` compiled at every edition. It also
  REJECTED legal '85 source: running to the period, it left the '85 printed order `MEMORY SIZE … PROGRAM COLLATING
  SEQUENCE … SEGMENT-LIMIT …` nowhere to put SEGMENT-LIMIT. kb/Work PB830 deleted it: the three '85 clauses are
  modelled rules gated at their nodes, and the residue is the error production.
- **`SPECIAL-NAMES. WIBBLE WOBBLE.`** is NOT a §2023:12.3.7.2 general-format violation and is not closed here.
  `implementorSwitchEntry` is `cobolWord ( IS? cobolWord switchStatusPhrases? | switchStatusPhrases )` — a
  continuation is REQUIRED (kb/Work PB716: a lone word reaches `unrecognizedClause`, COBOL1970) — and IS is
  un-underlined in the printed format, so a two-word entry is shape-legal as `device-name-1 [IS]
  mnemonic-name-3`. What refuses it is §2023:12.3.7.3 SR8 ("The implementor shall specify the names that are available
  for switch-name-1, feature-name-1, and device-name-1") — a semantic rule over the implementor's name table,
  `WiseOwl.Cobol.Editions/ImplementorNames.cs`, refused at bind as COBOL2241 (kb/Work PB862).
- **The §2023:11.2.1 header is BRACKETED, and the grammar now says so for every unit kind.** The OO units always had
  `(IDENTIFICATION DIVISION DOT)?`; the program and function units required the header, so `PROGRAM-ID. X.` as a
  unit's first line was COBOL0001 at every edition. `identificationDivision` now takes the header optionally,
  gated below 2002 as `identification-header-optional-2002` (X3.23-1985 required it). The text-level directive
  stages that must know where the first unit begins (COBOL-WORDS §2023:7.3.10.3 SR1, LEAP-SECOND §2023:7.3.17.3 SR1) read
  ONE test, `Preprocessor/CompilationUnitStart.IsAt` — the COBOL-WORDS copy had known only the header line.
- **The §2023:12.4.5.1 ASSIGN TO phrase is a LIST, and the grammar now says so.** Every format prints `ASSIGN [TO]
  {device-name-1 | literal-1} …` with the ellipsis on the inner brace pair; `assignClause` took ONE
  `assignTarget`, so `ASSIGN TO "a" "b"` was COBOL0308. It is `assignTarget+` (superset parse), and WHICH lists are
  allowed is §2023:12.4.5.2 SR5's implementor determination (`docs/CONFORMANCE.md` §7 DOC-A.1-71: one operand, or DISK /
  PRINTER then one operand), read at bind in ONE place, `Binding/AssignTargetRule`, and refused BY NAME
  (COBOL2256). A consequence for this mechanism: a word run after an ASSIGN operand is now further TO operands,
  not a residue clause, so it draws COBOL2256 rather than COBOL1970. A word that names a constant entry at
  an operand is literal-1 (§2023:13.10.3 SR2), held to §2023:12.4.5.2 SR4 (`AssignTargetRule.WordText`, kb/Work PB2500): the
  grammar cannot tell a constant-name from a device-name-1, so the one `cobolWord` alternative is decided at bind,
  the program's own declaration winning as it does for the LOCALE clause and the ALPHABET code-name.
- **The §2023:12.3.7.2 `dynamic-length-structure-clause` is modelled** (kb/Work PB829 finisher). It had no rule at all
  (`DYNAMIC LENGTH STRUCTURE DLS1 IS PREFIXED.` was COBOL0001 — DYNAMIC is a reserved token no alternative admitted,
  so the catch-all never saw it). `dynamicLengthStructureClause` writes the RENDERED format: STRUCTURE and IS
  optional (un-underlined), the PREFIXED / DELIMITED pair as `(…)+` with the at-most-once half of its choice
  indicators read by `ChoiceIndicators.AtMostOnce` at bind, and the context words STRUCTURE / SHORT / PREFIXED
  recognized by text through the parser base's `wordAhead` (the one `Word` funnel), each as the left-edge predicate
  of its own one-word rule. Gated below 2014 (`dynamic-length-structure-2014`); its semantics are
  `DESIGN-data-model.md` §2.1.
- **The FOR ALPHANUMERIC / FOR NATIONAL pair is read in ONE place** (kb/Work PB1075). Five formats print the same
  `{ IS x-1 [x-2] | { | FOR ALPHANUMERIC IS x-1 | FOR NATIONAL IS x-2 | } }` shape — the PROGRAM COLLATING SEQUENCE
  and CHARACTER CLASSIFICATION clauses (§2023:12.3.6.2), the file-level COLLATING SEQUENCE clause (§2023:12.4.5.7.2 Format 1),
  the SORT/MERGE COLLATING SEQUENCE phrase (§2023:14.9.40.2 / §2023:14.9.24.2) and the CODE-SET clause (§2023:13.18.13.2). The
  grammar writes the FOR phrases as a `+` superset; `ChoiceIndicators.ForPhrasePair` reads the pair and refuses a
  repeated alternative (§2023:5.2.6.4, COBOL2104) for all five, and `ChoiceIndicators.AlphabetPair` adds the IS form
  for the four whose operands are alphabet-names. `ForPhrasePairDriftTests` derives the repeated FOR-phrase rules
  from the grammar and fails on a binder that walks one itself. The file clause's Format 2 operand is a
  `dataReference` (a qualified data-name, SR6's subscript refused by name through `DataBinder.ClauseDataName`)
  resolved to the key ITEM among the file's RECORD KEY / ALTERNATE RECORD KEY items.

### 3.11 The required imperative-statement operand — the quantifier IS the rule (kb/Work PB396)

**The rule.** ISO §2023:5.2.6.2 gives the omission licence to BRACKETED portions only ("Brackets, [ ], enclosing a
portion of a general format indicate that the syntax element contained within the brackets … may be explicitly
specified or that portion of the general format may be omitted"), and §2023:5.2.6.3 requires one alternative of a
BRACE group to be explicitly specified. So an `imperative-statement-n` a general format prints outside brackets,
or stacks inside braces, is REQUIRED — and §2023:14.9.19.3 SR1 states the same cardinality for IF a second way
("Statement-1 and statement-2 represent either one or more imperative statements or a conditional statement
optionally preceded by one or more imperative statements").

**Where it lives.** In the QUANTIFIER, at every such position. `statementBlock : statement+` is the right
cardinality, so a BARE `statementBlock` reference already spells the format's own "one or more"; the defect was
that every USE wrote `statementBlock*`, restoring the zero case. The nine positions — IF's THEN and ELSE arms
(§2023:14.9.19.2), EVALUATE's WHEN clause (§2023:14.9.13.2), PERFORM's inline body and its WHEN / WHEN OTHER / WHEN COMMON
/ FINALLY bodies (§2023:14.9.28.2 Formats 2 and 3), SEARCH's and SEARCH ALL's WHEN bodies (§2023:14.9.37.2) — now all read
`statementBlock`, each with the rendered page and printed folio recorded in the `.g4` comment above it. The
ON EXCEPTION / AT END / INVALID KEY / ON SIZE ERROR / ON OVERFLOW families already spelled it that way.

**The drift guard, and why it is over the grammar SOURCE.** `RequiredImperativeStatementDriftTests` asserts that
NO `.g4` under `src/WiseOwl.Cobol.Frontend/Grammar/` contains `statementBlock*` or `statementBlock?` (with `//`
comments stripped, because the prose quotes the forbidden spelling to explain it), plus a population assertion so
the guard cannot pass vacuously. That makes the NEXT general format automatic: a phrase rule written with the
zero-admitting quantifier fails the build, which a per-verb list could never do.

**WHEN OTHER is the same format read one level up.** `[ WHEN OTHER imperative-statement-2 ]` is ONE bracketed
phrase that FOLLOWS the `{ … } …` repetition, because §2023:5.2.7 scopes an ellipsis to "the portion of the format
between the determined pair of delimiters" immediately to its left. It is therefore a trailing
`evaluateWhenOther?` on `evaluateStatement`, never a second alternative of the repeated clause — which is what
had made it admissible any number of times at any position, with `EvaluateBinder`'s `other = body` silently
discarding all but the last.

**The diagnostics (COBOL2072 / COBOL2073).** Because the grammar rules cannot match empty, the violation
arrives as a syntax error, and `CobolErrorStrategy` re-codes it in TWO arms — both structural, neither a table of
verbs. COBOL2072 fires when, AT the offending token, a statement block has begun and holds nothing: the parse is
re-simulated from the parser's state and real stack to that token (the same `ResimulationWalk` the closed-format
residue hint runs), and one CONTINUE stepped from a configuration that begins a statement directly in a
`statementBlock` lets the offending token follow. The statement is named from that configuration's stack, the first
`…Statement` rule above the block (`searchAllStatement` → "SEARCH ALL"; an ON SIZE ERROR phrase names its ADD).
**Why not the parser's own position (kb/Work PB3832).** A failed adaptive prediction reports the token where every
alternative died while the parser stands at the decision's FIRST token. After an open `IF … ELSE IF … END-IF` the
inner IF's optional END-IF is a dangling decision whose full-context prediction looks through the following
statements, so `IF LENGTH OF X = 30` failed at OF with the parser before the END-IF, whose next position admits every
statement start: the old test (expected set ⊇ FIRST(`statementBlock`), token in none) told the user an IF lacked its
imperative-statement and named IF for an empty SEARCH or PERFORM body. The same test was true after a complete
statement and after a condition the token wrongly continued (`IF A NOT <> B`, `IF A NOT <= B`). The hints that read an
expected set (the empty block, the figurative spelling) now read it at the offending token, and a report at the token
the previous report named is suppressed: the recovery that resumes at the decision's first token re-meets the same
fault, which drew the same COBOL0001 twice. The walk is not bounded: the dangling decision looks ahead to the end of
the sentence, and a walk that gave up at sixteen tokens left an empty block written after a long statement unnamed
(review R1-1); the sixteen-token bound now limits only where the closed-format residue may stand.
**A construct the prediction closed early (review R1-2).** An optional phrase is a decision whose exit alternative ends
the statement, and SLL prediction does not know what may follow a rule it leaves, so when the phrase's own
alternative dies further on (`ADD 1 TO A ON SIZE ERROR END-ADD`) the exit is the one viable alternative: the ADD
closes before ON, and the report stood at ON after a complete statement, where a period is expected (`COBOL0307` "A
period may be missing"), while inside an open IF the same block drew COBOL2072 naming ADD. So where the parser
stands at the reported token, and the construct it completed just before it can, re-simulated in full context from
its own start, take that token, the report moves to the token where that re-simulation dies and is read with the walk
there (`OffendingPosition.CarryForward`): every Table 12 phrase family now draws the same one diagnostic at
depth 0 and nested, the empty block COBOL2072 naming its statement and a failing statement the lone statement's
COBOL0001. A re-simulation that reaches the separator period without dying, or a token the closed construct cannot
take (`STOP RUN` then a paragraph name), leaves the report where it stands; so does a prediction refused by a semantic
predicate at the token (the walk evaluates none), and so does a structural hint (priority 0 or less) at the token where
the parser stands, which diagnoses the token as written; only a guess or no hint gives way. The WHEN OTHER arm (0b) asks
the same question before it reads a present body as a misplaced phrase (COBOL2073). The report covers every token from the parser's position through
the one it names, and a later report among them is the recovery re-meeting it.
**The tail of a construct closed early is discarded with its sentence (kb/Work PB3843).** The same early closure left the
RECOVERY a second fault to invent. An explicit scope terminator is optional (ISO §2023:14.5.3.2), so every statement ends where
its next token is not its own and the refusal is deferred to the sentence's period; by then the IF around `IF c MOVE 1 TO N
END-ADD MOVE 2 TO N END-IF.` is closed, and ANTLR's resynchronization resumed at the first token a statement could take and
parsed the rest as statements of a sentence the IF no longer belonged to: the true COBOL0306 at END-ADD was followed by a
false one at the IF's own END-IF, and a phrase no statement owns (COBOL2269: a second `ON OVERFLOW`, an `ON EXCEPTION` the
format does not print) by the stray COBOL0306 of its statement's END-x, a second COBOL2269 at its `NOT ON …` phrase, or
COBOL0901 at an END-x, and a repeated WHEN OTHER (COBOL2073) by the stray COBOL0306 of the END-EVALUATE. When the winning hint
of a report is one of those three codes (`CobolErrorStrategy.EndsAConstructEarly`:
the faults found AFTER the statements around the token had closed), the resynchronization of THAT fault stops only at the
sentence's separator period (`ConsumeUntil` through `BeginUnitTailDiscard`, which both the loop recovery of `Sync` and
`Recover` reach; the sentence's own period is consumed when the sentence is the rule that recovers), so the tail is
discarded with its sentence and the next sentence is parsed afresh. It is never a missing period (hint 0h is refused where a
period lets the sentence follow; a terminator cannot begin one), and outside a unit that ends at a period the base recovery
runs. `ParseRecoveryTailTests` sweeps every scope terminator the grammar spells, read from the same ATN map as the hint, against an
open and a closed enclosing statement, and pins the count of each row of the note.
**A refused operand orphans its phrase's words the same way, in an entry as in a sentence (kb/Work PB4173).** An operand of the
wrong kind inside a phrase (`OCCURS "A" TIMES`, `RECORD CONTAINS "A" CHARACTERS`, `PERFORM "A" TIMES … END-PERFORM`) is the
fault of hint 0i (COBOL5506, `CobolErrorStrategy.OrphansItsTail`): the rule that failed returns, and the words of its phrase
that follow (TIMES, CHARACTERS, the END-PERFORM) were met by the enclosing list as a clause or a statement of their own, a
false COBOL1941, COBOL1970 or COBOL0306 each. So that fault, but not the MISSING token (the recovery conjures it and the rule
goes on), is a fault whose tail the parser cannot place, and its recovery discards to the period of the nearest enclosing UNIT:
any rule that ends at a separator period (`EndsWithPeriod`, read from the ATN: the sentence, a data description entry, and
every entry or paragraph the grammar ends with a DOT; `ParseRecoveryUnitTailTests.ThePeriodTerminatedUnits_AreReadFromTheGrammar`
holds the list), not the sentence alone. The unit's own period is consumed
when that unit is the rule that recovers (`FinishUnitTailDiscard`).
**The discard also stops where the structure around the unit resumes (kb/Work PB4134).** A unit may lack its period, and the
period the discard ran to then belonged to the structure around it: `END PROGRAM A.`, the next program's `IDENTIFICATION
DIVISION.`, `END DECLARATIVES.`, the next section's `name SECTION.`, the `PROCEDURE DIVISION.` after a data entry. The tokens
eaten with the tail held a true second fault (`END PROGRAM 123.`) or the structure the next rule required. So the discard
stops, without consuming, where the parse of some rule AROUND the unit (every enclosing frame, from the unit's parent out),
completed, takes the next two tokens: `UnitTailDiscard.Resumes` asks a `ResimulationWalk` positioned at the end of each
enclosing rule in its real context (`ResimulationWalk.After`), and only for a token in that rule's follow set. It is the
ATN's follow and no list of words. Two tokens, because `END` alone is also the AT END phrase of a READ. A word and the period
after it is never a resumption when the unit itself may hold the word (`TokensWithin`): the unit's last operand and its period,
or a paragraph header, which no layout rule the parser knows tells apart, so a missing period before a paragraph header still
costs the header (the sentences after it are parsed afresh). It is a resumption where the unit cannot hold the word at all
(`PROGRAM-ID.` of a nested program). `ParseRecoveryUnitTailTests` pins the count of each row of the three notes.
**The unit's own list resumes too, where the unit opens with ONE token (kb/Work PB4214).** The entry that follows a faulted entry
without its period is the same list's next element, and the discard ate it up to ITS period: `01 X PIC X OCCURS "A" TIMES` then
`01 Y PIC 9 VALUE IS.` drew two diagnostics where three are due, the fault in Y lost. A sentence cannot resume at its own list's next
element (its next sentence begins with a verb the sentence itself may hold), so only a unit that opens with one token type
(`ParserGrammarFacts.SoleOpener`, read from the ATN: the level-number of an entry) is told from its own tail by that token. And the
token alone is not enough, since the entry holds integers (`OCCURS 2 STEP 3`, STEP a word behind a text predicate the walk does not
run): the opener and the two tokens after it must be what the unit's own follow takes, the head of an entry (`01 Y PIC`, `01 Y.`),
walked with the error productions left out (`ResimulationWalk.After(…, skipsErrorProductions: true)`; a residue run takes any word, and
`2 STEP W-STEP` would read as an entry with an unrecognized clause). A head the list does not take (`01 Y PIK 9.`) is not resumed at:
that entry is eaten with the tail, as before. `ParseRecoveryUnitTailTests` pins the repro and the tail integers that must not resume.
**What the one report reads (review R2).** Since the repeat is dropped, the first report must say everything it could:
every hint reads the position's expected set (`OffendingPosition.Expected`) for every report kind, never the text of
an exception's set, which a failed prediction does not carry. The expected-set guesses (the missing period COBOL0307,
STATUS / PROGRAM where a data-name stands, a literal where a data-name stands or the reverse, a KEY phrase after INDEXED BY,
a stray THRU, a missing BY) each say the token is refused there, so they read the set only where it does not hold the token. A
missing separator period after a statement (ISO §2023:14.5.1), a failed prediction at the next header, drew a bare
COBOL0001 until they did (R2-1). The rules open at the token, read off the walk (`ResimulationWalk.OpenRuleNames`), are
the invocations entered BEFORE it and still able to take a token: never a rule the closure enters at the token (every
statement rule, where a statement may begin) and never one its last token completed (the IF an END-IF just closed).
Counted, either gave a stray scope terminator its statement, and hint 13's COBOL0306 fell silent (R2-2, ISO §2023:14.5.3.2).
COBOL2073 fires on a WHEN OTHER phrase whose position
is wrong, separated from an EMPTY WHEN OTHER body by one token of lookahead past OTHER (and past PERFORM Format
3's un-underlined optional EXCEPTION). The wholly empty inline `PERFORM … END-PERFORM`, which fails on
`performStatement`'s own alternatives decision with the parser still before PERFORM, draws COBOL2072 since the
test reads the offending token's position (`AWhollyEmptyInlinePerform_IsRejected_WithTheNamedDiagnostic`).
`RequiredImperativeStatementDriftTests` pins both directions at depth 0 and inside the open nest: a truly empty block
of IF, ELSE, EVALUATE WHEN, PERFORM, SEARCH WHEN and every paired conditional phrase draws COBOL2072 naming its own
statement, and a block whose first statement fails inside it draws the lone statement's one diagnostic instead.

**A statement that ends before a phrase its format does not print (kb/Work PB906, PB3844).** The missing-period guess
(COBOL0307) asks whether a period lets the SENTENCE that starts at the token follow (`OffendingPosition.APeriodLetsTheSentenceFollow`:
the token and the rest of the sentence through its separator period, at most sixteen tokens), not only the token. A
context-sensitive word (IGNORING, RETRY, PREVIOUS ...) is a legal paragraph-name, so `WRITE R IGNORING LOCK.` took `. IGNORING`
for a new paragraph and sent the reader to the previous sentence; only the LOCK after it fails. Where the parser stands at a token
right after a statement it completed, that statement (re-simulated over every path, `OffendingPosition.StatementThatEndedBefore`)
cannot take the token, no period lets the sentence follow, and the token is no scope terminator (COBOL0306 names that), the
fault is a phrase the statement's general formats do not print there: hint 0h draws COBOL2269 naming the statement and citing ISO
§2023:5.2.1, an unprinted phrase, a bracket's second alternative, a repeated or out-of-sequence phrase alike. The statement named
is the innermost one whose format prints the word AFTER a statement it holds (`ParserGrammarFacts.TokensAfterANestedStatement`, read
from the ATN: the tokens that may follow a nested statement or block, through the end of the rules of the statement's own syntax: the
IF of a second ELSE, not the DISPLAY before it; a SET format is named SET); a word an enclosing statement prints only before its
nested statement (the `>` of an IF's condition after `IF c MOVE 1 TO A > 2`) ends no enclosing statement, so the nested one is named. A literal of a category the position does not take is no "data-name expected" guess
(`SET X TO "A"` expects an arithmetic-expression too, §2023:14.9.39.2 Format 1, so "not a literal" was false there): hint 0i
names the literal categories expected (COBOL5506, kb/Work PB3861), and the COBOL0308 guess is gone.
`ParseRecoveryHintTruthTests` pins both directions (PBHT38 a context-sensitive paragraph-name is a missing period; PBHT41-46).

**⚠ DETERMINATION (owner-overturnable).** The two IF formats stay ONE grammar rule, so `END_IF?` also admits
`IF X = 1 NEXT SENTENCE END-IF` — a Format-2 body under a Format-1 terminator that no single printed format
shows. It is ACCEPTED, unchanged, and behaves per §2023:14.9.19.4 GR4. That combination is a cross-format latitude
question rather than the cardinality slip §3.11 fixes, and refusing it would newly reject source this compiler
has always compiled; recorded here and in the `.g4` rather than inherited silently from the quantifier.

**The SEARCH formats (kb/Work PB446).** SEARCH's `[ AT END imperative-statement-1 ]` is the shared
`conditionalPhrases` (§3.16), whose association table gives both SEARCH formats the AT END phrase alone — the READ/RETURN
`NOT AT END` arm a shared SEARCH rule once carried leaked into BOTH formats — and
`searchAllStatement` carries exactly ONE `searchAllWhenClause` (Format 2's ellipsis is on the `[ AND … ]`
bracket) and no KEY phrase (the home-grown `searchAllKeyPhrase` was read by no binder). The complement is a syntax
error that `ParseErrorDiagnoses.SearchFormatShapeMessage` re-codes as COBOL2269 from the parser state
(CONTROL_FLOW_DESIGN D18). **NEXT SENTENCE stays a `statement` alternative** so that `statementBlock`
spells the printed `{ statement | NEXT SENTENCE }` braces; its POSITION is decided in the binder funnel
(`StatementBinder.IsNextSentenceArm`), because narrowing it in the grammar would re-parse the illegal
`IF A NEXT SENTENCE DISPLAY X.` with DISPLAY as the sentence's next statement — a silent change of meaning.

**The mnemonic-name slots (kb/Work PB2499).** Four statements print a `mnemonic-name-1` operand: ACCEPT Format 1
(`FROM`, §2023:14.9.1.2), DISPLAY Format 1 (`UPON`, §2023:14.9.11.2), SET Format 3 (`{ mnemonic-name-1 } … TO { ON | OFF }`,
§2023:14.9.39.2) and WRITE Format 1 (`ADVANCING`, §2023:14.9.51.2). A mnemonic-name is a WORD (§2023:8.3.2.2.16): it has no data
description to subscript or reference-modify, and no §2023:8.4.2.2.2 format qualifies one. So wherever the grammar CAN
tell the slot from an identifier it spells it `cobolWord` — `acceptSource`'s mnemonic arm, `displayUpon`,
`setSwitchPhrase` — and the suffix is a syntax error that `ParseErrorDiagnoses.MnemonicSuffixMessage` re-codes as
COBOL2269 from the parser state (the just-completed slot context for ACCEPT/DISPLAY; the SET statement whose
suffixed list ends at `TO ON|OFF` for Format 3). WRITE's slot shares identifier-2's `dataReference`, so only the
SPECIAL-NAMES registry tells them apart: `SequentialIoBinder.MnemonicOperand` asks the registry about the
reference's WORD and `BindAdvancing` refuses the suffix with the same COBOL2269 text. Both layers word it through
the one `Parsing/MnemonicNameSlot.SuffixMessage`. The ACCEPT and SET slots used to be `dataReference` with binders
that read only the word, so the suffix compiled clean and vanished.

### 3.12 The lexer keeps every distinction the standard draws (kb/Work PB510, PB569)

**One token per reserved word.** ZERO, ZEROS and ZEROES — and SPACE/SPACES, HIGH-VALUE/HIGH-VALUES,
LOW-VALUE/LOW-VALUES, QUOTE/QUOTES — are distinct §2023:8.9 reserved words. They are interchangeable ONLY where the
§2023:8.3.3.6.2 figurative constant is written, and that interchangeability is written ONCE, as the parser rules
`zeroWord` / `spaceWord` / `highValueWord` / `lowValueWord` / `quoteWord` (`CobolExpressions.g4`) that
`figurativeConstant` references. A general format that prints ONE spelling as a keyword (§2023:5.2.2) writes that token
and so admits no other: `BLANK WHEN? ZERO` (§2023:13.18.8.2), the sign condition's `ZERO` (§2023:8.8.4.7.2), OPTIONS
INITIALIZE's `BINARY ZEROES | HIGH_VALUES | LOW_VALUES | SPACES` (§2023:11.9.10.2). The lexer used to fold each family
into one token, which made the distinction unrecoverable and let every such format accept every spelling. The ONE
multi-spelling keyword rule left is `PIC : 'PIC' | 'PICTURE'` — §2023:13.18.40.3 SR5 makes PIC an abbreviation of
PICTURE everywhere — and `KeywordSpellingDriftTests.NoTwoReservedWords_ShareATokenType_ExceptPicAndPicture` derives
that from the spec tables and the lexer itself, so a re-fold fails the build naming the words. A misspelled keyword
is refused at the parse layer as COBOL2418 by `CobolErrorStrategy` arm 0d, which reads the families from the ATN
(the FIRST sets of the five rules): the expected set holds a sibling spelling but not the written one. The sign
condition is the one position where ANTLR's fallback (the alternative that finished the decision rule — the bare
operand) reports the failure at the preceding IS / NOT, or at the word with no ZERO in the decision-state
expected set; arm 0d recognizes that shape explicitly (procedure division only).

**§2023:13.18.40.3 SR7 is decided from the characters PICMODE delimited.** `PIC_STRING` trims ONE trailing
separator at its right edge (a '.' + space is the separator period, a ','/';' + space a separator — §2023:8.3.5 SR2
and 3). After the trims the token ends in ',' or '.' in exactly two situations: the separator period follows it
(legal — NIST NC125A's `PIC 9,9,…,9,.`), or a separator comma/semicolon does (`PIC 999,, USAGE …`,
`PIC 999., VALUE …`) — the violation, for BOTH symbols. `PictureSeparatorPeriodRule` checks every `PIC_STRING`
token once, after the post-lex rewrites in `Frontend.LexAndParse`, and yields a COBOL2419 `ScreenViolation`; a separator period necessarily ends the entry, so "last clause" needs no second test. It
covers every PICTURE parent (data, report group and screen description entries) because it never looks at the
parent.

**§2023:8.3.5's separator-context rules are decided the same way, by `SeparatorRule` (kb/Work PB1394).** The lexer skips
the separator space, so no grammar rule can see whether a separator was written — `N,M` and `N, M`, `"AB"N` and
`"AB" N` are the same token run. `SeparatorRule` runs beside `PictureSeparatorPeriodRule` in `Frontend.LexAndParse`,
over EVERY token of the unit (all channels), and judges each from the source characters beside it: rule 2 — a
COMMA / SUB_COMMA / SUB_SEMICOLON, or a lone ';' (the `SEMICOLON` token rides the HIDDEN channel so this rule sees it
and the parser does not), not immediately followed by a space → COBOL2631, except a numeric literal's
DECIMAL-POINT IS COMMA decimal point (a digit after, a digit / sign / operator character / '(' / space before — a comma
that begins a literal right after `*`, `/`, `=`, `<` or `>` is the decimal point, and the operator's spacing is the rule
broken, kb/Work PB2017), which the numeric-literal rules own; rule 3 — a DOT not followed by a space → COBOL2632 (a period inside a numeric literal or PICTURE
string is part of that token); rule 5 — every literal token of either mode (`LiteralTokens.Types`, the one set
`LiteralScreen` also reads) whose opening delimiter is not preceded by a space, '(' or '==' or whose closing
delimiter is not followed by a space, ',', ';', '.', ')' or '==' → COBOL2633, touching literals reported once.
The operator clauses that state their own separator context are decided at the same site (kb/Work PB1430): §2023:8.7.3's
concatenation operator '&' and §2023:8.7.4's invocation operator '::' "shall be immediately preceded and followed by a
separator space" → COBOL2993, naming the side that touches; when that neighbour is a literal the operator owns the
boundary and the literal's COBOL2633 stands down, so one missing space is one report. §2023:8.7.1's arithmetic operators
("preceded by a space and followed by a space", except that a UNARY operator needs no space against a left parenthesis)
are the same COBOL2993 but cannot be decided from the token run (kb/Work PB2017): whether a `+` or `-` is binary,
unary or no operator (a numeric literal's own sign, `LINE PLUS`'s `+`) is a question of grammar, so
`SeparatorRule.ArithmeticOperatorViolations` reads the PARSE TREE — `addOp` under `additiveExpression`, `mulOp` under
`multiplicativeExpression` and `POWER` under `powerExpression` are binary, `addOp` under `unaryExpression` is unary unless
`ArithmeticFormationRules.SignIsPartOfLiteral` makes the sign the literal's — and judges the characters beside each
through the one `OperatorSpacingMessage` verdict (a comma or semicolon followed by a space counts as the space, §2023:8.3.5
2)). It runs once per tree in `Frontend.LexAndParse` after the parse, and once per directive fragment in the
conditional-compilation stage's three fragment funnels (`DirectiveDiag.ScreenFragment`, beside `LiteralScreen`), so
every arithmetic expression — a statement's, a subscript's, a reference modifier's, a function argument's, a
`>>DEFINE` operand's — is held to it with no consumer to forget. "Separator space" is the lexer's own `WS` set plus the start and end of the text. The parse-recovery hints that
guessed at rule 5 on a parse error (COBOL0301/0302) are gone: the rule has one home. It applies to the main
compilation-group lex; the D2 keyword-omitted re-parse needs no second screen because every one of its tokens was
already a SUBSCRIPT-mode token of the main lex.

**One screen shape, one reporting entry (kb/Work PB6254).** Every token screen that runs beside the parse — the
unterminated-literal screen (`LiteralScreen`), `PictureSeparatorPeriodRule`, `SeparatorRule`'s three rule sets and the
embedded-block reading — yields `ScreenViolation(Token, Descriptor, Message)` and hands it to
`CobolErrorListener.Report(ScreenViolation)`, which locates it exactly as a syntax error is located. A screen never forges
a `SyntaxError` call and never spells a `[COBOLxxxx]` prefix into its message: the code travels as the descriptor, and
`SyntaxError` alone parses the error strategy's prefix. The listener's `MaxErrors` cap bounds the cascade one parse
fault starts, so it applies to `SyntaxError` only; each screen violation breaks a rule of its own and every one is
reported (`ScreenReportingDriftTests` pins both).

**COBOL-85's own operator spacing (kb/Work PB5989).** The §2023:8.7.1 exception for a unary operator beside a left parenthesis
is a 2002 addition: §1985:VI.6.2.2 says its operators "must be preceded by a space and followed by a space", so at COBOL-85
`ArithmeticOperatorViolations` admits a parenthesis AFTER a unary operator only from 2002 (`EditionInfo.UnaryOperatorMayTouchParenthesis`). A left parenthesis BEFORE a unary operator or a logical NOT stays accepted at 85, by the determination `docs/conformance/3/D-85-OPERATOR-SPACING.md`: the 1985 text itself writes `(NOT (a = b))` (§1985:VI.6.3.3) and `(- argument-2)` (§1989:p.A-34), so that one position admits two readings and GnuCOBOL decides it; every other position keeps the plain reading, and the glossary's Unary Operator (§1985:III.2) names the next symbol, not adjacency, so `-(M)` is refused. The same
edition states two more spacing sentences no later one carries: §1985:VI.6.3.1.1 "A space must precede and follow each reserved word
comprising the relational operator" and §1985:VI.6.3.2 "The logical operators must be preceded by a space and followed by a space".
`SeparatorRule.ConditionOperatorViolations` asks them over the same parse tree (`EditionInfo.ConditionOperatorsNeedSeparatorSpaces`,
COBOL-85 only; COBOL7672): every token of a `comparisonOperator` (a relation character is a special character word, a reserved word,
§1985:IV.4.2.2.1.3.1) and every AND, OR and NOT that is a direct child of a condition tier, through the one `OperatorSpacingMessage`
verdict with no parenthesis standing in for the space after, and one only before a NOT. The tree is what separates the OR of `GREATER THAN OR EQUAL TO` (a word of the
operator) from the OR connective.

**A prefixed literal is delimited whatever its content (kb/Work PB1441).** `X"`, `N"`, `B"`, `NX"` and `BX"` are
opening delimiters (§2023:8.3.5 SR5), so every prefixed body fragment is `<prefix> STR_BODY`; the §2023:8.3.3 content
repertoires (hexadecimal digits for X / NX / BX, '0'/'1' for B) are `LiteralScreen`'s COBOL2630, never the
lexer's — a body that spelled its repertoire fell back to IDENTIFIER + Format 1 literal on the first bad character,
which beside a data item of the prefix's name compiled as two operands. The literal rules have one ordered entry,
`CobolLiteral.SyntaxViolation` (repertoire, then grouping, then length), asked of the unit's tree by
`LiteralScreen` alone — over the unit's tree (`BinderDriver`) and over each compiler-directive operand's fragment, which
is lexed apart from the unit and so never on that tree (the conditional-compilation stage's three fragment funnels,
kb/Work PB1616: the literal rules, and in a compiled branch the edition gates of a literal's format, are COBOL0814 /
1635 / 2630 / 0900 there exactly as in the program text). A lexer action that ends a token early does
so through `CutTokenTo(length)`, which restores the column with the input position (kb/Work PB1728).

**A literal its line ends inside is still that literal's token (kb/Work PB3245).** The general formats close every
delimited literal (§2023:8.3.3.2.2, §2023:8.3.3.4.2, §2023:8.3.3.5.2), and one may stay open at the end of a line only when a
continuation line continues it (§2023:6.3.5 SR1, §2023:6.4.2) — which the reference-format stage has already joined, so a literal
still open when the text is lexed was never closed. `STR_BODY`'s closing delimiter is therefore optional: maximal munch
takes the closed form whenever the line closes the literal (a doubled delimiter is content), and otherwise the literal
runs to the end of its line, keeping its kind and prefix, so the parser reads the literal that was meant and draws no
cascade (the delimiter used to fall to `ANY_CHAR` and the content to lex as words: a run of unnamed COBOL0001s). The four
literal tokens share one action, `OnDelimitedLiteral`, which gives back an open literal's trailing spaces and ONE trailing
period through `CutTokenTo`, so `DISPLAY "HELLO.` still ends its sentence (a closed literal ends on its quotation
symbol, so the action needs only the match's last character to know it has nothing to cut).
`CobolLiteral.IsUnterminated` is the one question the report asks; `CobolLiteral.SplitLiteral` declines an open literal, so the §2023:8.3.3
rules and the format gates never judge its content. `LiteralScreen.ReportUnterminated` names each one (COBOL5563) — over
the unit's TOKEN stream in `Frontend.LexAndParseOnce`, first of the post-lex rules, because the open literal is usually why
the parse fails and a unit whose parse fails is never bound; and over each directive fragment in
`ScreenFragment`, whose verdict it joins (an open literal has no value to evaluate). The rule is not the reference-format
stage's: a literal open on a line an `>>IF` omits is legal (§2023:7.3.16.4 GR3), and conditional compilation runs after that
stage. The text-manipulation stage reads COPY and REPLACE before the lexer, and its text-word scanner runs an open
literal to the end of its line the same way, so its statement cursor asks the same `LiteralScreen.ReportUnterminated` of
every literal text-word it consumes, operand or pseudo-text alike, and that report is the statement's first error
(kb/Work PB4176: `COPY "ABC` drew COBOL2450 "not an alphanumeric literal" and then COBOL2449 at the next line's word).
`>>COBOL-WORDS` names its own case (its SR2 defect).

### 3.13 The characters of a COBOL word, and the ONE fold that compares words (kb/Work PB1402)

ISO §2023:8.3.2.1 makes a COBOL word basic letters, basic digits, hyphen, underscore and **extended letters**; §2023:8.1.3.2 GR4
makes the extended letters Annex B less the basic characters, and GR3 b) / GR4 b) compare words by folding uppercase to
lowercase with Annex C. Three pieces, each in one place:

- **The lexical class** — `CobolCharacterRepertoire.IsWordCharacter` (Editions), mirrored by the lexer's `EXT_CHAR`
  fragment in `NAME_BODY` / `NAME_TAIL`: the basic word characters plus EVERY character outside the basic repertoire
  except the noncharacters the text stages use as markers. It is a SUPERSET of Annex B on purpose: the lexer reads
  UTF-16 code units (a supplementary letter is two surrogates, both in the class), it has no edition, and a character
  outside Annex B must be NAMED rather than end the word with "unexpected". Every text-stage word scanner (the
  directive line, `>>DEFINE` / `>>COBOL-WORDS` word shapes, the fixed-form word-continuation test) asks the same
  predicate, so all stages agree where a word ends. The lexer also takes a word that STARTS or ENDS on an underscore
  (`_A`, `A_`, `_`) whole, as an ill-formed IDENTIFIER (the last two `NAME_BODY` alternatives, kb/Work PB4234), so that
  §2023:8.3.2.1's "The hyphen or underscore shall not appear as the first or last character" is named by the legality
  below instead of the word being split at the `_` into "unexpected '_'". A hyphen at an edge is not taken whole: it is
  also the arithmetic minus and a sign, and only the parse says which (§2023:8.3.1 makes `-B` one character-string, §2023:8.7.1
  makes `A -B` a subtraction missing its space). So `A-` lexes as IDENTIFIER MINUS, and `WordCharacterScreen` joins
  each run of ADJACENT word-character tokens that holds a MINUS back into one word (`A-`, `-A`, `END-IF-`) and asks it
  the legality below, except a run whose MINUS the tree made an arithmetic operator (an `addOp`: §2023:8.7.1's boundary,
  `SeparatorRule.ArithmeticOperatorViolations`, one report per boundary) and a hyphen followed by digits alone (a
  numeric literal's sign). A word token inside a joined run is judged only as part of it (kb/Work PB4278).
- **The legality** — `CobolCharacterRepertoire.SeparatorPositionViolation` (the edition-free hyphen/underscore position
  rule, COBOL2773 at every edition; at COBOL-85 the underscore gate COBOL0900 also applies, and the edge is no 2023
  removal), then `CobolCharacterRepertoire.Violation(word, edition)` over the edition's Annex B.3 position classes
  (anywhere / not first / medial), asked by `CobolWordRule` from `WordCharacterScreen` and the directive
  stages: COBOL2773 for a character outside the edition's Annex B or a B.3 item 2 character first; the construct
  `user-word-character-removed-2023` (COBOL0902) for a character only COBOL 2023 refuses (E.2 item 4); the construct
  `user-word-extended-letter-2002` (COBOL0900) below 2002 for an extended letter — but a character that NO edition's
  Annex B holds (U+00A0, the euro sign) is no extended letter, so `CobolCharacterRepertoire.ViolationAtEveryEdition`
  makes it COBOL2773 at every target, COBOL-85 included, worded by what the character is (kb/Work PB4130). The gate is decided per CHARACTER (`CobolCharacterRepertoire.HasExtendedLetter`: any character some edition's Annex B holds), so a word holding both an extended letter and such a character draws the gate (COBOL0900) and COBOL2773 at COBOL-85 (kb/Work PB4156). The tables are COBOL 2023's, transcribed list for list
  from the standard by `scripts/spec/gen_annex_bc.py`; COBOL 2014 has its OWN repertoire, Annex B of `specs/ISO_COBOL_2014.md`
  (`B2014Letters`, `B2014Special`, `B2014Additional`, `B2014Combining`, also from `gen_annex_bc.py`), whose special and combining characters
  §2014:8.1.2.1 GR4b bars from the first AND the last place (the medial class; 2014 has no not-first class, so U+00B5 last in a word is COBOL2773, kb/Work PB6221); COBOL 2002 has its OWN repertoire, Annex C.2 of `specs/ISO_COBOL_2002.md` (TR 10176:2001, narrower
  than 2014's), whose special characters (C.2.1's row and C.2.2's MIDDLE DOT) and combining characters §2002:8.1.2.1 GR4b bars
  from the first AND the last place — both the medial class, the combining ones taken from the rows 2014's Annex B.3.1
  labels combining, since 2002 Annex C labels none (kb/Work PB5702). `AnnexBCDriftTests` re-reads
  every list from the three specifications. A word's length is counted in characters (code points), so a combining
  character counts separately (GR4 c).
- **Where the legality is asked (kb/Work PB3845).** `WordCharacterScreen` (Frontend/Parsing), over the words of the
  compilation: every `IDENTIFIER` token that holds an underscore or a character outside the basic repertoire gets the
  underscore gate (`user-word-underscore-2002`), the extended-letter gate and the Annex B test, one report per distinct word
  (the Annex C fold). `IDENTIFIER` is the only token built from `NAME_BODY`, so the walk covers a name slot, a phrase word
  and a word the grammar cannot place alike (a keyword token never holds an extended letter: a keyword matches on the basic
  letters alone, below). It began as a check in the bound-tree funnel (`VisitCobolWord`), which never
  runs on a source that does not parse, so the U+00A0-only line of golden `pb1660-nbsp-only-line-is-not-blank` was
  answered "cannot parse near STOP" without the cause. One body (`Check`), two word sources chosen by whether the binder
  will run: a compilation whose frontend reported ANY error (a parse that failed, or one that parsed beside a separator,
  PICTURE or preprocessor error: `CompilerDriver` stops before the binder on any) is screened by
  `Frontend.LexAndParseOnce` over the lexer's whole token stream (`RunOnTokens`, reporting through a frontend `BagSink` in
  its cursored form, next to that error; a word of a fixed-form debugging line that is a comment, channel
  `ABSENT_DEBUG_LINE`, is not a word); any other by `BinderDriver` over the tree's words (`RunOnTree`, through the
  compiler's sink, so the reports sit beside the binder's own diagnostics and do not stop the compile before it), once for
  each text of the group (`GroupBindContext.Texts`: the written tree and the expansions of skeletons read from the repository,
  kb/Work PB4649, so "one report per distinct word" is per text and a report is positioned by `ExpansionToken.CursorOf`,
  which carries an expansion's region; DESIGN-external-repository §10.5). The one text that is not words is a comment-entry (`AUTHOR. JOSÉ` is a legal '85 comment), which the parse tree
  names by its single context `commentEntry`; the six paragraph rules call it. The directive stages scan their own words
  and ask `CobolWordRule` themselves (a directive leaves the text before the lexer runs).
  **The order it reports in (kb/Work PB4131).** The frontend screen needs the failed parse, so it reports after it, but the word
  it names is why the parser died at the NEXT token: `LexAndParseOnce` screens into a bag of its own and
  `DiagnosticBag.AddBeforeEffects` places each report before the first parse report of the same file at or after its position
  (a tie going to the cause). So the COBOL2773 for a word reads before the COBOL0001 it explains, a parse error before the
  word stays before it, and the placement is the one place, for every diagnosis the screen makes.
- **The fold** — `CobolNames` (Runtime, because the run-time externalized-name match needs it too): `Fold`, the
  `Comparer` every name table uses, `Same` / `StartsWith` / `EndsWith` / `Contains` over spans, and `UpperFold`, a
  word's one upper-case spelling (the fold with the basic letters raised), which is the key wherever a user-defined word
  is compared by ordinal, or as the name of the environment variable a PARAMETER phrase reads
  (`ConditionalCompilationProcessor.ParameterText`, DOC-A.1-49 / DOC-A.1-55; kb/Work PB2990). No compiler, frontend or Editions file compares a word by
  `OrdinalIgnoreCase`, keys one by the host's `ToUpperInvariant`, or compares one with a keyword through it
  (`CobolNameFoldDriftTests` scans EVERY project under `src`, derived from the directory list, minus the named
  subtrees that hold no COBOL word, and the Runtime is one of them: a string that is not a COBOL word says so on
  its line; kb/Work PB2845). **The fold applies a C.2 pair only when both letters are basic or both extended (kb/Work PB4420,
  owner decision 2026-11-01, GnuCOBOL's reading of 4) b), which names the corresponding lowercase EXTENDED letter).**
  `gen_annex_bc.py` DERIVES the pairs that cross, from the three lists (C.2, E.2 item 14, E.3.3 item 6), into
  `CobolNames.NotApplied` and leaves them out of the applied lists: today `(0130,0069)` and `(212A,006B)` at every edition and
  `(0131,0069)` in the 2002/2014 table. `CUSTOMER-İD` and `CUSTOMER-ID` are two names. `AnnexBCDriftTests` re-reads the
  lists from the spec and holds that the applied lists are the standard's less the crossing pairs, that those pairs are
  `NotApplied`, and that no character at or above U+0080 folds to ASCII at any edition. The table is COBOL 2023's, and COBOL 2002 has its OWN case mapping,
  Annex D of `specs/ISO_COBOL_2002.md` (§2002:8.1.2.1 GR4c; 600 pairs, `CobolNames.D2002Mappings` from `gen_annex_bc.py`; kb/Work PB5702),
  which lacks mappings 2023 has for characters 2002's Annex C permits (the Roman numerals U+2160.., U+2126, U+212B, Georgian U+10A0..) and
  prints (0256,0189) beside (0189,0256). COBOL 2014's is 2023's with Annex E reversed, whose one observable difference is
  E.2 item 14's (03C2,03C3) (U+03C2 → U+03C3 before 2023). The lexer writes each character whose edition fold differs from
  2023's in its edition's key (`CobolNames.EditionSpelling`, primed through `TokenRetypes.PrimeLexer`), and the one comparer then
  answers for the edition. A character the edition does NOT fold while 2023 does (U+2160 at 2002) has no key the 2023 table
  leaves alone, so it is written as one private-use stand-in character per key (`CobolNames.Reserved`; U+E000.. for a BMP
  key), which no word may hold: the character screen and the error strategy read such a word's WRITTEN text back from its
  input (`CobolWordRule.WrittenText`), so COBOL2773 still names the character the user wrote; a name that leaves the compiler as an
  external name, the ASSIGN operand's host file name, is read the same way (`AssignTargetRule`), and the diagnostics that print a procedure-division
  reference's name (the COBOL1639 family of `NameResolution.ReportUnidentified`) and a clause's words (`DataBinder.Spelled`) read the written
  token too (`WrittenSource`). So does every other printed spelling of a declared or referenced word: one reader, `CobolWordRule.WrittenSpelling`
  (the word as the programmer wrote it, the lexer's spelling returned unread for a word of basic characters), is asked where a binder keeps the
  word it declares or quotes. A data-division clause operand keeps its written words beside the comparison ones (`WrittenDataName.NameAsWritten`,
  `QualifiersAsWritten`; `WrittenDataName.Written` is what a diagnostic quotes), a procedure-name's message text reads its words written
  (`ProcedureNameShape.AsWritten`), and each declaration the symbol table enters carries the written spelling of its declaring token
  (`NameEntry.Written`, from `DataItem.WrittenName`, `Condition88.WrittenName`, `IndexDeclaration.WrittenName`, `FileModel.WrittenName`,
  `ReportModel.WrittenName`, `CommunicationDescription.WrittenName`, a paragraph's or section's header and a constant's name token):
  the listing's data map and cross-reference print it (`SymbolEntry.Name`) and sort by the comparison spelling (`SymbolEntry.Fold`). The data
  item's own name inside a diagnostic about that item (`DataItem.CobolName` in a message) and a REDEFINES target still show the stand-in
  (kb/Work PB6176). A LITERAL that names a word (an AS literal, a CALL / CANCEL / `ADDRESS OF` target, an INVOKE method name)
  is source text too, so it is written in the same spelling when it is formed (`ExternalizedNames.FormInEdition`,
  `OoBinder.OoMethodNameOf`; kb/Work PB2840); a name held in a data item is formed by the same function, which the
  emitted C# calls with the compiled program's edition (`RuntimeApi.ExternalizedNameInEdition`; kb/Work PB2991),
  because the run time compares every name by the 2023 table and carries no edition of its own. A C# identifier derived from a word keeps its extended letters, escaping only those C# cannot hold
  (`DataItem.IdentifierCharacters`); one whose word IS the identity (a class, interface, method, property, program
  or formal) is `DataItem.WordIdentifier`, the `Sanitize` of the word's `UpperFold`, so two spellings of one word are
  one C# member and two words are two (kb/Work PB1965: the host's upper-casing wrote final sigma and sigma alike at
  2023, CS0111). The EXTERNAL-file group, the SR14/SR15 WHEN census, the REPOSITORY specification table and the
  Editions word tables (`CobolWordsMap`, the §2023:8.10 and implementor-name tables) are keyed by
  the same comparer (the directive catalog is keyed by keyword, below): `WiseOwl.Cobol.Editions` references the runtime, the foundation layer below it
  (`DESIGN-architecture-review.md` §8.1), for the fold. A default externalized name and the run-time EXTERNAL
  identities (`DataItem.ExternalItemIdentity`, `FileEntryIdentity.Of`'s word segments) are written in the
  word's `UpperFold`, so the ordinal comparison at run time agrees with Annex C.
- **A keyword matches on the basic letters alone; the fold is a user-defined word's (kb/Work PB4240, PB4312; owner
  decision 2026-10-31, GAP-REVIEW question 2).** §2023:8.1.3.2 GR3a treats the basic letters case-insensitively, and 4) opens
  "Extended letters in user-defined words are subject to the following rules", so the Annex C fold of 4) b) governs
  user-defined words only. Three Annex C pairs run from an extended letter to a BASIC one — U+0130 → i, the Kelvin sign
  U+212A → k, and before 2023 the dotless i U+0131 → i (E.2 item 14) — and a word holding one is never the keyword it
  resembles: `DİSPLAY "HI"` is no DISPLAY statement (COBOL0001), `>>İF` heads no directive, `DEFİNED` is no defined
  condition (COBOL1619). Nor is it a user-defined word that FOLDS to one: since kb/Work PB4420 the fold applies none of the
  three (above), so `01 DİSPLAY PIC X.` is a user-defined word of its own, legal (§2023:8.3.2.1 SR1 forbids only the reserved word
  DISPLAY) and a name no basic spelling reaches. Because no extended letter folds to a basic one, the fold-keyed word tables
  (`ReservedWords`, `ContextSensitiveWords`, `ImplementorNames`) and the compiler's ~30 direct comparisons of a reserved
  word, system-name or implementor-name with a keyword literal through `CobolNames.Same` / `UpperFold` (e.g. FILLER,
  ZERO, ALL, LINE-COUNTER, the CONVERT format words, the class-condition keywords) answer exactly as the basic-letter
  comparison does; `AnnexBCDriftTests.NoCharacterAboveAscii_FoldsToAscii` and `EveryKeywordPopulation_IsBasicCharactersOnly`
  prove it, so those sites keep the fold and need no second spelling of the question. The lexer's keyword rules read this way (the grammar's
  `caseInsensitive` folds A-Z and a-z only); every keyword read outside them goes through ONE class,
  `WiseOwl.Cobol.Editions.CobolKeywords` (`Same`, `StartsWith`, `EndsWith`, `Spelling` — the basic letters raised,
  everything else as written — and `Comparer`): the directive expression's `DEFINED` (`CobolLexer.RetypeDirectiveKeyword`, on the source's
  text, never its edition spelling), the directive word of every directive line (`CompilerDirectiveLine.Word`, so the
  catalog, `Frontend.LeftDirectives`, `DirectiveSiteProcessor`'s sets and the conditional-compilation switch never see
  `>>İF` as IF), the directive catalog and its operand words, the operand keywords of `>>EVALUATE`, `>>DEFINE`, `>>FLAG`,
  `>>TURN`, `>>COBOL-WORDS`, `>>LISTING`, PUSH/POP and the THRU of a compile-time range, the division cursor and the
  comment-entry paragraph names, the COPY and REPLACE phrase words (`TextWord.IsWord`), and the lexer probe's map
  (`CobolKeywordTokens`). **The by-name classifier is one of them (review finding R2-1).** A word the lexer leaves an
  `IDENTIFIER` (the §2023:8.10 words CLASSIFICATION, SEGMENT-LIMIT and their kind, the §15 phrase words, the SET locale
  categories, the ALPHABET coded-set names, and every parser text predicate, `CobolParserCoreBase.Word`) is recognised
  through `CobolWordsMap.Is` / `.Resolve` and `CobolWordsRewriter.TokenIs` / `.CanonicalWordOf`, and these compare on the
  basic letters alone: `Resolve` returns the canonical word of a synonym, null for a de-reserved word, and otherwise the
  word in its `CobolKeywords.Spelling`, so no caller `UpperFold`s the word first (that is a user-defined word's fold, and it
  would make `CLASSİFİCATİON` the keyword before the map could tell). The map's keyword tables (the words a directive
  UNDEFINEs or SUBSTITUTEs) are keyed by `CobolKeywords.Comparer`; its synonym table is keyed by the fresh user-defined word
  and so by the fold. The `>>COBOL-WORDS` existing word (literal-1/3/4) is written in its keyword spelling, so
  SR3 refuses `UNDEFINE "DİSPLAY"` (`CobolWordsCategoryPass.Run`); an intrinsic function name is a word the
  standard defines (§2023:8.11), so `IntrinsicCatalog` is keyed by `CobolKeywords.Comparer` too and `FUNCTION İNTEGER` names no
  function (COBOL1501). `CobolNameFoldDriftTests` holds it: no `OrdinalIgnoreCase` (which raises U+0131 and U+017F
  to I and S) in any `.cs` or `.g4` under `src`, no `Resolve(CobolNames.UpperFold(…))` anywhere, and no `CobolNames`
  comparison in the Frontend or Editions with an upper-case keyword literal (`"DISPLAY"`, `"LC_"`, `"IDENTIFICATION
  DIVISION"`) or a parameter named `keyword` or `word` (a deliberate fold says `// Annex C: <why>`: the `>>TURN`
  exception-name prefixes, compared as `ExceptionCatalog` compares the names). **The fold decides a user word's identity,
  never its spelling (kb/Work PB4312).** A diagnostic names a word in its `CobolKeywords.Spelling` — the letters the source
  writes, the basic ones raised — and never in its fold, which lowercases an upper-case extended letter: the
  `>>COBOL-WORDS` fresh word (literal-2/5/6) is kept in that spelling (`CobolWordsDirectiveProcessor.Spelled`; the map's sets,
  SR5's set and the §2023:8.9 / §2023:8.10 tables compare it through their fold comparers), and the §2023:8.9 funnel
  (`VersionConformancePass.FlagReservedUserWord`) looks the word up by its fold and names its spelling, so `RESERVE "café"`
  then `01 CAFÉ` reads `'CAFÉ' is a reserved word`, never `'CAFé'`.
- **The encoding of the grammar itself** (kb/Work PB1944) — ANTLR reads a `.g4` in the JVM's default charset (UTF-8 on
  Java 18+ and on Linux, Cp1252 on Windows CI's JVM), so `Invoke-Antlr4CSharp.ps1` passes `-encoding UTF-8` and every
  grammar file is valid UTF-8 without a byte-order mark (`GrammarEncodingDriftTests`). The encoding is declared, so
  no grammar has to avoid non-ASCII text to dodge the JVM default. A character that does not display (a control
  character or a noncharacter such as `EXT_CHAR`'s U+FDD0 to U+FDEF, U+FFFE and U+FFFF) is written as a Unicode escape
  so a reader can see it; a displayable character may be written raw (owner 2026-10-04). A raw noncharacter in a set read as three Latin
  characters under Cp1252 and failed Windows CI's warnings-as-errors build with `warning(180)` when nothing declared
  the encoding.

---

### 3.14 Procedure-division general formats the superset grammar leaves to a named refusal (kb/Work PB351, PB1146)

**The posture.** The grammar parses the UNION of what the procedure division's formats print, so a refusal can NAME
the rule (the §3.11 posture, and `ExpressionFormationPass`'s for the suffix order). The screens live in ONE pre-bind
parse-tree pass, `Compiler/Validation/ProcedureFormatPass.cs`, run right after `IntegerOperandPass` from
`BinderDriver.Bind`, at every edition (each rule is the same in 1985, 2002, 2014 and 2023).

**An imperative-statement operand holds no conditional statement (COBOL2796; §2023:14.5.1, Table 12).** Every
conditional phrase spells its operand `statementBlock`, which is `statement+`, so `READ F AT END IF X = 1 … NOT AT
END …` compiled. §2023:14.5.1: a conditional statement is "any statement with a conditional phrase that is not terminated
by its explicit scope terminator", and an imperative statement may be one only "delimited by its explicit scope
terminator". Which statement a [NOT] phrase belongs to is §2023:14.5.3.3's rule (§3.16), so in `SUBTRACT … ON SIZE ERROR ADD
1 TO D NOT ON SIZE ERROR … END-SUBTRACT` the NOT phrase is the ADD's and the ADD is the conditional statement refused;
the message then quotes §2023:14.5.3.3 as well (kb/Work PB3830). The classifier, `Binding/ConditionalStatements.IsConditional`, reads both halves off the parse — a
conditional phrase is written when the statement's OWN syntax holds a `statementBlock`, and the terminator is the
token `END_` + the statement's Table 12 name (`Table12StatementNames`) — so a new statement rule is classified with
no edit. The pass screens every `statementBlock` whose parent is not `ifStatement`: IF's statement-1/statement-2 is
the one operand that may END in a conditional statement (§2023:14.9.19.3 SR1), so the strict reading is the default and
a NEW phrase rule is screened automatically. `Table12StatementNameDriftTests` re-derives the terminator column from
the scraped Table 12 and proves the proxy sound (only a row with a conditional phrase, or PERFORM with its REQUIRED
END-PERFORM, reaches a `statementBlock`).

**Format 1 (with sections) versus Format 2 (without sections) (COBOL2797; §2023:14.2.1, §2023:14.4.1).** The rule
`(declarativePart | sentence)* (paragraphDefinition+ (sectionDefinition | declarativePart)* | sectionDefinition (sectionDefinition | declarativePart)*)?` is the union of the two formats, and each
section holds the paragraphs that follow its header (`sectionDefinition : … sentence* paragraphDefinition*`), as
§2023:14.4.2 says: "A section consists of a section header followed by zero, one, or more successive paragraphs. A section
ends immediately before the next section or at the end of the procedure division". The section owns its paragraphs
in the SHAPE (kb/Work PB4230), never as alternatives of one loop (`(sectionDefinition | paragraphDefinition)*`): in that
shape a paragraph after a section header can either stay in the section or close its loop and be the division's own,
both derivations accept every token to the next section header or the end of the division, and full-context LL
prediction, the pass every program whose SLL pass bails takes, scans that far at every paragraph header. The cost is
quadratic in a section's paragraphs (measured: a legal 400-paragraph section with one `SET p TO NULL`, 112 s; CCVS
DB201A, 58 s; 6.8 s and 1.4 s in this shape). Here the continuations after a section's last paragraph (another section
header, an end marker, a nested source unit, the end of input) differ from `paragraphName DOT` within the header's own
tokens, and `ProcedureDivisionShapeDriftTests` holds that bound under LL prediction. Rendered from PDF page 557: Format 1
prints ONE bracketed DECLARATIVES portion and nothing between the header (or END DECLARATIVES) and the first section
header; §2023:14.4.1 adds "If one paragraph is in a section, all paragraphs shall be in sections". So once a division has
a section or a DECLARATIVES portion, a leading sentence, a paragraph outside every section, or a second DECLARATIVES
portion is refused — one diagnostic per violation kind, at its first occurrence.

**One rule for `SET receivers TO sender` (kb/Work PB4231; §2023:14.9.39.2).** Formats 1, 5, 7, 8, 9, 14, 16 (bare) and 17
share the shape `SET { operand } … TO operand`, and only the receivers' categories tell them apart, which is the
binder's question (DESIGN-binder-bound-tree §3.8). The grammar writes the shape ONCE, `setToStatement : SET
setToReceiver+ TO setToSender`, with Format 7's receiving brace as the receiver and `setToSender : predefinedNull |
dataAddressIdentifier | arithmeticExpression`. It must never be split across `setStatement`'s alternatives by the
sender's form: it was (`setToValueStatement`, `setObjectReferenceStatement`, `setAddressStatement`), all three could
consume `NULL`, and after `SET X TO NULL` SLL held the three at shared ATN states with no state owned by one of them, so
ANTLR's conflict heuristic stopped and took the lowest, the arithmetic rule, which needs `AS` or `::` after NULL. The
SLL pass bailed at the next token and the whole file was parsed again under LL, the pass whose quadratic paragraph scan
the section reshape above removed: 75 of the corpus's 95 legal programs that bailed SLL did so on this shape alone, and
`setStatement` reported 125 context sensitivities on the LL pass. With the one rule the sender's arm is decided at its
left edge, NULL first, by the token after NULL; the corpus's SLL-bailing legal programs fell to 20 (none at a SET) and
the SET decisions report no context sensitivity. The arithmetic expression derives every object-reference shape but the
bare NULL (an object-view, an inline invocation, SELF / SUPER, a function-identifier are `primaryExpression` arms), so
no `objectReference` arm follows it. `SetToStatementSllDriftTests` parses every sender shape the way the SLL pass does
and under the LL profiler; `PrintedFormatAlternativeDriftTests.SetToSender_OffersNullFirst_AndSetStatementOffersOneToRule`
holds the arm order and the single rule.

### 3.15 One rule per printed operand shape (kb/Work PB2114)

A general format names its operands by metalanguage (`identifier-n`, `literal-n`, `integer-n`), and the grammar
writes each SHAPE of operand once, as a rule every position with that shape names. A copy written inline at a second
position accepts the same input, so nothing but the `.g4` shows it, and each copy grows its own binder dispatch over
its own generated accessors.

| Rule | Shape | Positions | Bound by |
|---|---|---|---|
| `sendingOperand` | `literal \| functionCall \| inlineMethodInvocation \| dataReference`: a SENDING `{identifier-n \| literal-n}` (§2023:8.4.3.1.2 Formats 1 and 4 are identifiers) | the operands of ADD, SUBTRACT, MULTIPLY, DIVIDE ahead of TO / FROM / BY / INTO, MOVE, the WRITE / REWRITE / RELEASE FROM phrases, INITIALIZE REPLACING, every INSPECT operand after identifier-1 | `MoveBinder.SendingOperand` (INITIALIZE first admits NULL on the literal slot, §2023:8.4.3.10.3 SR1; INSPECT applies its own §2023:14.9.22.3 SR3 screens); the arithmetic verbs bind it through the expression spine |
| `arithmeticPhraseOperand` (written `+` at every position) | Format 1's receivers `{identifier [rounded-phrase]} …` or a GIVING form's one sending operand, every shape with an optional ROUNDED | ADD TO, SUBTRACT FROM, MULTIPLY BY, DIVIDE INTO, DIVIDE BY | `ArithmeticBinder.Format1Receivers` / `GivingSendingOperand`, through `ArithmeticOperandRole` |
| `arithmeticGivingPhrase` | `GIVING {identifier [rounded-phrase]} …` | ADD, SUBTRACT, MULTIPLY, DIVIDE | `ArithmeticBinder` |

The arithmetic phrase operand is written as WIDE as the union of its formats on purpose (kb/Work PB2144): a shape
one format prints and another does not (a second operand, a ROUNDED, a literal where Format 1 wants a receiver)
must reach `ArithmeticBinder` at every verb and draw the one COBOL1689 refusal there. While MULTIPLY's BY kept its
own wider rule and ADD / SUBTRACT / DIVIDE INTO a narrower one, the same error was a named refusal at MULTIPLY and
a parse error (COBOL2269) at the other three, and DIVIDE's REMAINDER formats bound the INTO phrase whole, so `INTO
B C` compiled clean; DIVIDE's BY phrase, which prints the same sending operand in Formats 3–5, wrote
`sendingOperand` and parse-errored on both shapes. The fold only widens what parses; its oracle is the whole gate
and the four verbs' refusal goldens, the owner having exempted it from the token-stream differential
(DESIGN-architecture-review §8.4). A position whose printed shape differs is not a copy: an identifier only (INSPECT's identifier-1, GO TO
DEPENDING, STRING / UNSTRING's sender), an identifier or an integer (PERFORM TIMES, WRITE ADVANCING), and the
argument forms of CALL and INVOKE. DISPLAY's `{identifier-1 | literal-1} …` IS this shape but still writes the set
inline: naming the rule parses every legal DISPLAY identically and moves the error-recovery boundary, so `DISPLAY
COLUMN.` (a data item named by a reserved word) counts more syntax errors on its way to the §2023:8.9 funnel's named
diagnostic. It is the drift test's one recorded exemption until that recovery is settled.

`SendingOperandDriftTests` fails when any rule other than `sendingOperand` offers its four shapes as sibling
alternatives, and `ArithmeticOperandRoleDriftTests` pins the one mixed-role rule. A unification is proven
behavior-neutral by a token-stream and parse-tree-shape differential over every lexer input the three test
assemblies produce, with the new wrapper rules flattened (DESIGN-architecture-review §4 item 3).

A literal position admits a constant-name too: "constant-name-1 may be used anywhere that a format specifies a literal
of the class and category of constant-name-1" (§2023:13.10.3 SR2; kb/Work PB780). So a slot that prints `literal-n` writes
the literal rule beside a word alternative (`literal | dataReference`, or `literal | cobolWord` where no identifier
stands), and the binder asks `ExpressionBinder.LiteralAliasOf` for the word. `ConstantNameLiteralPositionDriftTests`
derives every literal reference from the `.g4` text in both directions: a reference with no word beside it is argued
as a position no constant-name stands in (a level-number, the 1985 STOP literal, the non-ISO ENTRY), and every slot
that admits a word is witnessed by an enabled 2002+ golden writing a declared constant-name in that rule's word arm
(it compiles strict, so the binder admitted the word as the literal) or argued (a compiler directive's operand,
SR2's own exception; the declined SCREEN, VALIDATE and message-server facilities; the deleted VALUE OF and PADDING
CHARACTER clauses). The two slots where a word is also a system-name, ASSIGN's device-name-1 and LOCALE's
external-locale-name-1, are witnessed like the rest (`pb2500_assign_constant_name`, `pb2500_locale_constant_name`):
the program's declaration of the word wins (kb/Work PB2500). The `integer-n` positions are `IntegerOperandSlotDriftTests`'s (`integerOperand`).

### 3.16 The paired conditional phrases — one rule, one association decision (kb/Work PB3830)

**The rule.** §2023:14.5.1 Table 12 lists each statement's conditional phrases — [NOT] ON SIZE ERROR (ADD, COMPUTE,
DIVIDE, MULTIPLY, SUBTRACT), [NOT] ON EXCEPTION (ACCEPT, CALL, DELETE, DISPLAY, RECEIVE, SEND), [NOT] INVALID KEY
(DELETE, READ, REWRITE, START, WRITE), [NOT] AT END (READ, RETURN; SEARCH's AT END alone), [NOT] ON OVERFLOW (STRING,
UNSTRING) and [NOT] END-OF-PAGE (WRITE) — and §2023:14.5.3.3 gives ONE association rule for all of them, in the paragraph
that closes the clause (rendered, PDF page 566: it follows list item 4 unindented): "Any phrase encountered is the next
phrase of the most-recently preceding unterminated statement with which that phrase may be syntactically associated.
If all permitted occurrences of a phrase have already been specified for a given statement, a subsequent occurrence
of that phrase is not syntactically associated with that statement." The owner's requirement (2026-10-26): "all COBOL
paired conditional phrases should be handled grammatically in the same consistent manner".

**The shape.** ONE rule spells them: `conditionalPhrases : ({conditionalPhraseAssociates($ctx)}? conditionalPhrase)*`,
`conditionalPhrase : NOT? conditionalPhraseHead statementBlock`, and `conditionalPhraseHead` holds every phrase
keyword (ON, AT and KEY optional, §2023:5.2.3). Every owning statement writes `conditionalPhrases` bare at the position its
format prints the phrases (ACCEPT and DISPLAY after their optional positioning phrase, independent of it). The 18
per-statement rules it replaced (`arithmeticOnSizeError`, `computeOnSizeError`, `callExceptionPhrases`, `readAtEnd`,
`readInvalidKey`, `writeAtEndOfPage`, … `searchAtEndClause`) are deleted, and every binder asks for its family
through the ONE reader, `Frontend/Parsing/ConditionalPhrases` (`KindOf`, `Find`, `HasFamily`), and binds the pair by
ROLE through `PhraseBlocks.Bind` — §2023:5.2.6.4's choice indicators let the two be written in either order.

**The decision.** `ConditionalPhraseAssociation.Associates` is the predicate's whole body: a phrase joins the statement
that owns the loop exactly when one of the statement's printed general formats, AT THE TARGET EDITION, admits it
together with everything the statement already wrote and it is not already written (`Owners`: one row per owning rule,
its formats' phrase brackets — READ's AT END and INVALID KEY are two formats, so they never meet on one READ). "Everything
written" includes the **selectors**, the syntax elements only some of a rule's formats print (`Format.Unprinted`, each a
`Selector`): READ NEXT, PREVIOUS and ADVANCING ON LOCK are §2023:14.9.30.2 Format 1 only and KEY IS Format 2 only; WRITE
ADVANCING is §2023:14.9.51.2 Format 1 only; a COMPUTE whose right side is a boolean-expression and no arithmetic expression
is §2023:14.9.8.2 Format 2, which prints no SIZE ERROR phrase. A selector is what the SOURCE wrote, never which alternative
the parser took: `Selector.AlsoPrinted` names a written element that also reads as syntax of the other formats, and
such an element selects nothing. The one such element today is a sole figurative ZERO, which parses through COMPUTE's
boolean-expression alternative but is a §2023:8.8.1.1 arithmetic expression, so `COMPUTE X = ZERO ON SIZE ERROR …` owns its
phrase; `ComputeFormats.SoleFigurativeZero` is that reading, shared with `ArithmeticBinder`'s re-route to Format 1
(branch review R2-1 of PB3830: the selector read the parse alternative, refused the legal statement and moved a nested
COMPUTE's NOT ON SIZE ERROR outward). A format whose unprinted selector the statement wrote admits none of its phrases, so
`READ R INVALID KEY READ G NEXT RECORD NOT INVALID KEY … END-READ` gives the NOT phrase and END-READ to READ R (branch
review R1-1 of PB3830: a table of phrase brackets alone gave them to READ G, silently). A selector is looked for in the
owner's own syntax only — a child rule, or the alternative a child bracket rule chose — never inside an expression or a
nested statement. A rule whose formats print different brackets either splits them across grammar rules (DELETE
record / file) or carries selectors (READ, WRITE, COMPUTE, ACCEPT, DISPLAY). ANTLR's
greedy loop supplies "most-recently preceding": the innermost open statement is asked first, and when it declines,
its loop ends, the statement ends (§2023:14.5.3.3 2) c), 4) b)) and the next enclosing owner is asked. So `SUBTRACT … ON
SIZE ERROR ADD 1 TO D NOT ON SIZE ERROR …` gives the NOT phrase to the ADD (COBOL2796 then refuses the ADD as a
conditional statement in an imperative-statement, §3.14), while `READ F AT END ADD 1 TO X NOT AT END …` gives it to the
READ. **The superset reading, last of all:** a phrase only an earlier edition prints (CALL's `ON OVERFLOW`, 85–2014,
ISO/IEC 1989:2002 §2002:14.8.4.1 Format 1) still associates with its statement for the conformance pass to name
(COBOL0882) — but only when no enclosing open statement may take it at the target edition, so at 2023 `STRING …
NOT ON OVERFLOW CALL "P" ON OVERFLOW …` is the STRING's (legal), and at 85–2014 the CALL's (COBOL2796). Reading the
edition here is the one sanctioned phrase-association read of `EditionReadDriftTests`. The superset relaxes the EDITION
only, never a selector. A phrase NO open statement may take — a second ON SIZE ERROR, a CALL's NOT ON OVERFLOW, a READ's
INVALID KEY beside its AT END or after its NEXT, a WRITE's INVALID KEY after ADVANCING, a boolean COMPUTE's ON SIZE ERROR
— is a syntax error that `CobolErrorStrategy` names COBOL2269 from the parser state
(`ConditionalPhraseAssociation.UnownedPhraseMessage`, which names the selector that ruled the formats out).
**The presumed reading, last of all too (kb/Work PB1528).** Only the screen formats of ACCEPT (§2023:14.9.1.2 Format 3) and
DISPLAY (§2023:14.9.11.2 Format 2) print [NOT] ON EXCEPTION, and they differ from Format 1 by the CATEGORY of their operand
— screen-name-1 where Format 1 writes identifier-1 — which the parser cannot see. Selectors still rule the screen format
out where syntax can (a literal, function-identifier, inline-invocation or second operand, UPON, NO ADVANCING, FROM:
`Format.Unprinted`); the positioning phrase proves it (`Format.ProvedBy`); and a statement that writes neither holds
the format only PRESUMED, so a phrase joins it only when no enclosing open statement may take the phrase at the target
edition by any reading — the superset reading's rule. A legal program never loses a phrase this way (after a device
ACCEPT / DISPLAY a phrase is an enclosing statement's or the program is in error), and an inner screen statement that
yields its phrase is still refused by name (Annex A.4.2 is declined: `AcceptDisplayBinder.ScreenFormatOf`). A top-level
statement whose presumed phrase reaches the binder with an operand that proves to be no screen-name is named COBOL2269 by
`AcceptDisplayBinder.DeviceFormatPhrase` (Format 1 prints no exception phrase), never COBOL1707. The phrases
were once bound to the positioning phrase instead (a rule `screenTail`) to stop that stealing, which left the legal
unpositioned `ACCEPT screen-name-1 ON EXCEPTION …` a parse error where COBOL1707 belongs. Should the screen module ever
be claimed, the presumed reading must become a parse-time screen-name test, scoped per program.
One consequence for error recovery: an owner's `conditionalPhrases` is entered, and so added to the tree, even when no
phrase is written, so a hint that asks which construct ENDED just before the offending token descends through
`ParseTreeTail.LastWrittenRuleChild` (ACCEPT … FROM / DISPLAY … UPON's mnemonic suffix, SEARCH ALL's second WHEN),
while `UnownedPhraseMessage` keeps `LastRuleChild`, because the empty loop is the ended statement it looks for.

**Why a context-dependent predicate, and why the loop lives in the shared rule.** The predicate reads `$ctx`, so ANTLR
evaluates it only in `conditionalPhrases`' own decisions, with that rule's context; when an inner statement's prediction
reaches an OUTER loop's predicate through the follow links it treats it as true instead of asking it with the inner
context (a context-free predicate would be evaluated there with the wrong context and kill the exit path). For the same
reason the owners write the rule bare: an owner-level `conditionalPhrases?` decision would reach the predicate one rule
deep and ignore it. One consequence for error recovery: a syntax error just after an owner's fixed part now surfaces
in the next element's rule (the empty loop exits), so a hint keyed on the statement walks up to it
(`CobolErrorStrategy.NearestSearchBeforeWhen`).

**The printed order, an edition fact the association does not read (kb/Work PB5158).** Each `Format` lists its phrases
in the order it prints them (`Format.Printed`; `Phrases` is the same set, for the membership tests), and every pair prints
the positive phrase first. The order binds only at COBOL-85: "Clauses must be written in the sequence given in the
general formats" (§1985:IV.2.1), and ISO/IEC 1989:2002 Annex F.2 item 33 lets the conditional phrases "be specified in
any order" (§2002:F.2; the 2023 formats' choice indicators, §2023:5.2.6.4, and RETURN's §2023:14.9.34.3 SR4). The
association stays order-blind at every edition: at 85 a phrase written after its NOT twin can belong to no enclosing
statement either (each 1985 format prints one pair, and the enclosing statement has written the phrase or its twin
already, or a phrase of another pair), so reading the order there would move no
phrase and would only trade the named refusal for an anonymous syntax error. The refusal is the conformance pass's,
on recognition: `VersionConformancePass.ParseArm.VisitConditionalPhrases` asks
`ConditionalPhraseAssociation.OutOfPrintedOrder` of every owner's loop and reports the construct
`conditional-phrases-any-order-2002` (COBOL0900) at the late phrase, so a statement that gains the rule later inherits
the check with its `Owners` row. Witnessed by `ConditionalPhraseOrderTests` (every owner 85 prints a pair for, both
orders, at 85 and 2002).

**Held by** `ConditionalPhraseDriftTests`: Table 12's conditional-phrase column, scraped from the transcription, equals
the owners' phrases at the latest edition statement by statement; exactly the owners write the rule, bare; no other
rule spells a phrase keyword; every head alternative names one family; every Table 12 statement whose general formats
(scraped from §2023:14.9) print different phrase brackets is split by rule or carries selectors, and every selector is its
owner's child rule or a child bracket's alternative. The conformance cases of
`cases/14.5.3.3-Implicit-scope-termination/` pin each family both ways.

### 3.17 Every name slot carries a classifying label (kb/Work PB5925, DESIGN-listing.md section 6.7.1)

Every place the grammar lets the programmer write a NAME (a transition into `cobolWord`, `reservedGatedWord`, a name rule
or a reference rule, or a token that is an alternative of such a slot) carries an ANTLR element label whose prefix says
what the name does there: `ref` (a reference), `qual` (a qualifier), `def` (a definition), `nn` (a word that names nothing
the program declares: an implementor-name, an exception-name, a keyword or literal beside a name) or `name` (inside a name
rule's own body, deferring to each use). A label is a prefix, a capitalized name and an ordinal, unique in its rule
(`refDataReference1=dataReference`, `defProcedureName1=procedureName`, `nnBoolean1=BOOLEAN`). The labels change no parse;
the listing's cross-reference reads each name's class from them.

`GrammarNameSlotDriftTests` (Unit) computes the slots from the generated parser's ATN (nothing lists them) and is red on a
rule whose slots and labels are not one for one, so a rule added or changed with an unlabelled name slot fails at test
time, naming the rule and the slot. DESIGN-listing.md section 6.7.1 defines the name rules, the reference rules and the
alternative-of-a-slot tokens. A test that reads a rule's shape from the grammar's TEXT reads it through
`tests/_shared/GrammarSource.cs` (`GrammarSource.Read`), which removes the labels, so the shape it checks is the grammar's.

## 4. Current → target module changes

| Action | From | To | Why |
|---|---|---|---|
| delete | `Grammar/CobolDialect.g4` | — | dead: unreferenced by any C#/csproj/script (§1.1) |
| delete | `Grammar/CobolParserGenerics.g4` | — | dead: unreferenced (§1.1) |
| delete | `Grammar/CobolParserJsonXml.g4` | — | dead + non-ISO (§1.1) |
| delete | `Grammar/CobolParserOO.g4` | — | dead: stale duplicate of live `Core/CobolOO.g4` (§1.1) |
| delete | `Grammar/CobolPreprocessor.g4` | — | dead: stale duplicate of hand-written `Preprocessor/` (§1.1) |
| delete | `Grammar/.antlr/`, `Grammar/Core/.antlr/` | — | committed IDE build-output caches; one caches a dead grammar (§1.8) |
| split | `Core/CobolExtensionsJsonXml.g4` | `inlineMethodInvocationStatement` → `Core/CobolOO.g4`; rest deleted | separate the one live 2023-OO rule from the non-ISO JSON/XML; delete non-ISO (§3.4) |
| delete | `jsonStatement`/`xmlStatement` + arms in `CobolParserCore.g4:716-717` | — | non-ISO, 0 spec hits (hard invariant 6) |
| create | — | `tests/version-matrix/cobol-words.json` | single declarative source for context-sensitive words (§3.3a) |
| create | — | `scripts/gen-cobol-words.ps1` | generate lexer HashSet + `cobolWord` + drift-check vs reserved-words.json (§3.3a) |
| create | — | `Grammar/Core/CobolWords.g4` (parser fragment), `Parsing/CobolLexerWordSet.g.cs` (lexer partial class) | generated word-set outputs (§3.3a) |
| refactor | `Core/CobolLexer.g4:30-72` `_dataNameTokens` | consume generated word-set | delete the hand-synced HashSet (§3.3a) |
| refactor | `CobolParserCore.g4:26-73` `cobolWord` | import generated alternative list | delete the hand-synced rule (§3.3a) |
| refactor | `Core/CobolLexer.g4:726-776` SUBSCRIPT `SUB_*` | shared `fragment` bodies with DEFAULT tokens | one tokenization rule per literal shape (§3.3b) |
| delete | `Parsing/EditionGateHints.cs` (207 loc) | — | no recogniser exists: identity is carried by the committed-match annotation; gating in the `VersionConformancePass` (§3.2) |
| refactor | `Parsing/CobolParserCoreBase.cs` | add the committed-match `Construct(ConstructId)` action + `ConstructIds` side table; keep only the two forward-detects (`retryPhraseAhead()`, `boolExprAhead()`) | constructs name themselves on match; delete signature table + double-sourced dialect (§3.2, §1.5) |
| refactor | grammar `{isXXXX()}?` edition predicates | dropped — superset parse + `{Construct(ConstructId.X);}` annotation actions | every construct parses at every `--std`; the pass gates (§3.2) |
| refactor | `Parsing/CobolErrorStrategy.cs:113` | drop the recogniser call; emit structured `Diagnostic`; host the token-keyed vendor JSON/XML→COBOL0313 hint | edition diagnosis moves to the `VersionConformancePass`; keep structure (§3.2, §3.4, §3.8) |
| create | — | `WiseOwl.Cobol.Editions` assembly | shared lowest layer both Frontend + Compiler reference (§2 D4) — owned by DESIGN-edition-framework.md |
| move | `EditionGateHints` metadata / preprocessor severity copies | `WiseOwl.Cobol.Editions` (`ConstructRegistry`, `EditionSeverityPolicy`) | one edition-metadata + one severity source (§1.5, §3.6) |
| move | `Diagnostics/DiagnosticBag.cs` ns → `WiseOwl.Cobol.Frontend.Diagnostics` | become the ONE pipeline diagnostic bag | one diagnostic model (§3.8) |
| create | — | `Cst/` extension members and rule tables (`DataDescriptionCst`, `DataReferenceCst`, `ClosedFormats`, …) | the rule-bearing reads of the generated contexts, written once (§3.7; kb/Work PB2731) |
| edit | `Frontend.cs:135` `catch (Exception)` | `catch (ParseCanceledException)` + `RecognitionException` | stop masking predicate/lexer-action bugs (§3.5) |
| edit | `Frontend.cs:16` stale banner; `:103-105` throw | correct banner; record internal diagnostic | doc drift + exception-boundary consistency (§1.7, §3.6) |
| edit | `Invoke-Antlr4CSharp.ps1`, csproj | `-PackageName $(AntlrNamespace)` | package name in one MSBuild property (§3.5) |
| edit | `.gitignore` | add `**/.antlr/` | prevent re-committing IDE caches (§1.8) |

---

## 5. Migration plan (keep the battery green at every step)

Each numbered step is an independently-committable, individually-green change. Order chosen so no step
depends on a later one and the highest-risk items (word-set generation, predicate-drop migration) come after the safe
deletions build confidence.

**M1 — dead-grammar + cache deletion (zero-risk).** Delete the 5 unreferenced `.g4` files and the `.antlr/`
caches; add `**/.antlr/` to `.gitignore`. Nothing generates or imports them → build + full battery unchanged.
Verify: `dotnet build` regenerates identically; the full battery (conformance + legacy guard) green.

**M2 — JSON/XML quarantine.** Move `inlineMethodInvocationStatement` into `Core/CobolOO.g4`; delete the
JSON/XML rules, the two `statement` arms, `jsonXmlExceptionPhrases`, and the empty fragment; remove the
`EditionGateHints` JSON/XML arm (its COBOL0313 disposition relocates to `CobolErrorStrategy` as a
token-keyed vendor hint, §3.4); drop the `json-generate-2014` version-matrix row. Verify: inline-invoke
golden still parses; no conformance test asserted a JSON/XML parse success (grep the test corpus first); full
guard green. This is the hard-invariant-6 close.

**M3 — build hygiene.** Package name → MSBuild property (performs the `Generated` namespace rename); narrow
the `Frontend.cs` catch; fix the stale banner + the line-count `throw`→diagnostic. The namespace rename
touches every `using Core =` consumer — a mechanical, compiler-verified sweep. Verify: clean build on
Windows AND WSL/Linux (portability is the known risk area); battery green.

**M4 — namespace cleanup (preprocessor + parsing) — DONE (PHASE 01).** The front-end files declare `WiseOwl.Cobol.Frontend.*`.

**M5 — single-source word set.** Create `cobol-words.json` from the current `_dataNameTokens` + `cobolWord`
contents (mechanical extraction), write `gen-cobol-words.ps1` + the `CobolWordsDriftTests`, wire the
generated fragments into the lexer/parser, delete the hand-maintained HashSet + rule. The drift test and the
full parse of the conformance corpus prove byte-identical tokenization. Highest-value dedup; medium risk
(tokenization changes are wide) — land it alone, guard-fast + full guard.

> The word set is single-sourced per §3.3a: `tests/version-matrix/cobol-words.json` → `scripts/gen-cobol-words.ps1`
> → the `Grammar/Core/CobolWords.g4` parser fragment (the imported `cobolWord`) + the committed
> `Parsing/CobolLexerWordSet.g.cs` lexer partial (the subscript-trigger set), cross-checked by RW-1 and guarded by
> `CobolWordsDriftTests`. `.tokens` output is byte-identical to the retired hand-synced sources.

**M6 — `WiseOwl.Cobol.Editions` extraction.** (Coordinated with DESIGN-edition-framework.md — that doc owns it; the
frontend's part is to consume `EditionInfo`/`ConstructRegistry`/`EditionSeverityPolicy` and delete the
preprocessor metadata/severity copies.) Verify: version-matrix accept/reject unchanged across all four
`--std` values.

**M7 — superset migration: drop the edition predicates.** After M6 (so `ConstructId`/`EditionInfo` exist):
migrate the version-gated constructs in small batches (each batch = one commit, one regen, one guard-fast —
the `feedback_grammar_version_factoring` discipline): drop the `{isXXXX()}?` predicate, add the
committed-match construct-id annotation, and gate at a bind-side `ConstructRegistry.Check` site until the
`VersionConformancePass` skeleton funnels all `Check` sites (the residue-first sequencing, batch record, and
pass skeleton are owned by `DESIGN-version-conformance-pipeline.md` §5 Stages 1–3). The two load-bearing
forward-detects (`retryPhraseAhead()`, the `boolExprAhead()` ENTRY) are the only predicates that remain.
When the last batch lands, delete the reverse-signature recogniser (`ReservedWordEditionHints`); the vendor
JSON/XML COBOL0313 disposition relocates to `CobolErrorStrategy` as a token-keyed hint. Verify per batch:
the version-matrix rows for those constructs still emit COBOL0900 with the same wording; the
duplicate-diagnostic case the dossier reproduced is now single. This is the biggest correctness win and the
most steps — do it incrementally, never as one batch.

**M8 — `Cst/` reads.** A read that carries a rule and is repeated over a generated context moves into `Cst/` as an
extension member of that context, paced by the binder work. The generated contexts stay public to `frontend.parse`'s
consumers (DESIGN-architecture-review §8.1); the wrapper structs are deleted (kb/Work PB2731). Verify continuously:
the binder's output bound tree is unchanged (differential oracle + conformance).

**Rollback posture:** M1–M4 are trivially revertible. M5/M7 are the risk points — each is gated behind its
own drift/matrix test and the full legacy guard, and each is landed as the *only* change in its commit so a
regression bisects to one step.

---

## 6. Risks

- **R1 (M5, high-blast):** the generated word-set could tokenize differently from the hand-maintained
  HashSet if the extraction misses a word (e.g. a word present in `cobolWord` but absent from
  `_dataNameTokens` today, which would be a *latent existing* asymmetry the generation would expose).
  Mitigation: the extraction script diffs the two current sources and fails on asymmetry, forcing the owner
  to resolve it as a real spec question before generation; the drift test + full-corpus parse are the net.
- **R2 (M7, correctness):** dropping a predicate changes the parse space, and the two surviving
  forward-detects are the delicate sites — `boolExprAhead()` shares the comparison DFA, and
  `retryPhraseAhead()` must resolve the OPEN name-list collision exactly per §3.2 (a missed real gate must
  degrade to a neutral parse error, never a wrong edition claim). Mitigation: one batch per commit with the
  FULL legacy guard; the version-matrix negative fixtures (every gated construct probed below its edition)
  are the regression net; annotation actions run only on committed matches, so speculative parses cannot
  mis-name a construct.
- **R3 (M2): retired.** The legacy compiler that also parsed via this front-end is deleted (P15 Cut 2), so no legacy test can depend on JSON/XML parsing.
- **R4 (M3, portability):** the package-name property + regen must work identically on Windows and Linux
  (the flat-output hazard). Mitigation: the existing portable-regen logic is untouched; only the
  `-package` argument value changes; verify on WSL per `reference_wsl_linux_repro.md`.
- **R5 (M8, scope creep):** `Cst/` could balloon into a second data model. Mitigation: its extension members are
  strictly 1:1 with grammar rules and compute no semantic state — enforced by code review; semantic facts belong to
  the binder's model.
- **R6 (cross-doc coupling):** M6/M7 depend on `WiseOwl.Cobol.Editions` (DESIGN-edition-framework.md). If that assembly
  slips, M7 blocks. Mitigation: M1–M5 + M8 are independent of it and deliver most of the frontend cleanup;
  sequence M6/M7 after the editions assembly lands.

---

## 7. What explicitly does NOT change (and why)

- **The single SUPERSET-grammar model** (one grammar, no per-edition forks) — correct and cheapest for
  four-editions-in-one; edition legality is the `VersionConformancePass`'s job, and we remove duplication
  *around* the grammar, not the one-grammar model itself.
- **The two-stage SLL→LL parse** — proven, subtle, and not a smell; untouched.
- **`ZeroTokenRewriter`'s algorithm** — untouched, but ⛔ **its INPUT vocabulary changed and the line that stood
  here ("proven … untouched") was hiding a defect** (fix-queue PB48). The pass reads adjacency to `(` / `)` as
  proof that a figurative ZERO sits inside parenthesized arithmetic. An argument list is delimited by those same
  characters, so every bare `ZERO` argument was converted to an arithmetic zero before any function was known and
  `FUNCTION LOWER-CASE(ZERO)` was rejected as class numeric — legal source, refused. ISO §2023:8.4.3.2.3 SR6 makes the
  argument-list paren categorically not a grouping paren, so the LEXER now types it `FNARG_LPAREN`/`FNARG_RPAREN`
  from the `_fnParenStack` it already maintains, and the rewriter's rule became true as written. The pass also
  gained the reference-modification `COLON` as arithmetic context (§2023:8.4.3.3.3 SR4 — both positions are arithmetic
  expressions), because a ref-mod written directly after a function name is delimited by FNARG parens too.
  ⛔ **One grouping paren is no longer arithmetic context; a pair around the ZERO alone is** (kb/Work PB2734). A
  plain `(` also groups a CONDITION (§2023:8.8.4.9), so the single-paren arms made `IF (WS-A = ZERO)` compare an
  alphanumeric item with the numeric literal 0 (a silent wrong branch against §2023:8.3.3.6.4 GR4, where `IF WS-A =
  ZERO` compares it with "000") and made `IF (N IS ZERO)` a parse error. Inside an arithmetic paren a ZERO's other
  neighbour is an operator, whose own arm rewrites it, or the matching `)`; so the pass rewrites at a paren only
  for `( ZERO )` (`ZeroTokenRewriter.IsParenthesizedAlone`), and a ZERO with one paren beside it keeps its
  figurative identity.
  ⚠ `refModPart` accepts BOTH paren flavours: SR6's precondition is "if a function's definition **permits
  arguments**", a catalog question no lexer can answer, so after a zero-argument name that token is the ref-mod.
  ⚠ The FUNCTION of `ADDRESS [OF] FUNCTION word` (§2023:8.4.3.12.2) heads no function-identifier — its operand is a
  prototype name or identifier-1 — so the lexer does NOT retype the `(` after that word: it is identifier-1's
  subscript or reference modifier (`_functionIsAddressOperand`, kb/Work PB1416).
  ⚠ **The rewriter is the standing answer to "where does figurative ZERO become arithmetic".** The one position no
  adjacency arm reaches, a SOLE ZERO with no operator or paren pair beside it (`COMPUTE X = ZERO`, `ADD ZERO TO X`),
  keeps its figurative token and is read as the arithmetic zero by the binder (`ComputeFormats.SoleFigurativeZero`,
  kb/Work PB51; `ExpressionBinder.NonNumericInNumericContext`); a subscript or ref-mod ZERO is rewritten by its
  operator or the ref-mod COLON (kb/Work PB50). ⛔ **The word ALL before ZERO is the figurative constant's own
  optional word** (§2023:8.3.3.6.2 Format 1, `[ALL] ZERO`), so the pass reads the left-hand context past it (`1 + ALL
  ZERO`, `- ALL ZERO`, `(ALL ZERO)`), and `primaryExpression`'s arm is `ALL? ZERO_ARITH`, which carries the ALL to the
  binder's §2023:8.3.3.6.3 SR1a edition gate (`ExpressionBinder.ZeroOperand`, the numeric reading of the figurative
  ZERO for both of its parse forms: accepted at 85, COBOL0902 from 2002; kb/Work PB3846; a direct-shape subscript or
  ref-mod position is read by `PositionBinder.BindPosition` as `PositionConstant(0)` and asks the same gate through
  `FigurativeAssociation.GateAllZeroAsArithmeticOperand`; kb/Work PB3960). ⛔ **A sign touching the digits of the
  next literal is that literal's sign, never the ZERO's operator** (kb/Work PB3962): §2023:8.7.1 makes a binary operator a
  character "preceded by a space and followed by a space", and §2023:8.3.3.3.2 SR2 makes a sign the "leftmost character of
  the literal", so `DISPLAY ZERO -1`, `CALL "P" USING ZERO +1` and `88 C VALUE ALL ZERO -5` are operand lists of two
  operands and keep the figurative (`ZeroTokenRewriter.IsSignOfNextLiteral`, read off the token positions). The
  rewriter used to read the sign as an operator and the list no longer parsed; the VALUE-list reader that patched one
  such list after the parse (`DataBinder.RewrittenAllZeroRawText`) is deleted. ⛔ **Where the grammar wants an
  arithmetic expression that same list reading fails to parse, so the parse decides the position** (kb/Work PB3981):
  `ReservationGateRewriter.ParseToFixpoint` asks `ZeroSignReading.Revise` after each pass, which turns a ZERO whose
  touching sign is a syntax-error offender into `ZERO_ARITH` and parses again (`COMPUTE X = ZERO -1` is COBOL2993
  like `Y -1`, not a generic parse error), taking it back if the arithmetic reading fails there too. ⛔ **The same round
  takes a figurative ZERO that is itself the offender** (kb/Work PB4120, PB4172): a slot the grammar types
  arithmetic-expression alone refuses the figurative, and a bare ZERO there (`SET IX TO ZERO`) is put on trial as
  `ZERO_ARITH` the same way — so `AdmittedKinds.Refusal` names "the figurative constant ZERO" wherever the parse expects
  `ZERO_ARITH`, with no neighbour test of its own. ⚠ The
  `ZERO_ARITH` token's text stays "0" (several readers parse the text of an arithmetic operand), so a diagnostic that
  quotes an operand node spells it with `WrittenSource.Of`, never `GetText()` (kb/Work
  PB3961: `PERFORM VARYING X FROM 1 BY ZERO + 1` printed `'0+1'`). ⛔ `RepoDrift`'s `MessageOperandTextDriftTests` holds
  this for the whole compiler (kb/Work PB5979: `X OF Q` printed `XOFQ`, `KY OF IREC` printed `KYOFIREC`): a `GetText()` of a
  multi-token parse context (a one-token word, read from the grammar, and a terminal node are exempt) is refused in an
  interpolation hole, in a `+` that holds a string literal, or in a local that feeds either. ⚠ A `GetText()` of a qualified
  name that is a KEY or a compared VALUE stays (the glued text is the whitespace-insensitive identity two sites agree on: `StorageClaimScan`,
  the linkage-root and report-counter keys), so the rule has no "anywhere" form; a text handed to a message through a method parameter
  (`ExpressionBinder.ScreenIndexNameOperand`) is the caller's to spell with `WrittenSource.Of`.
- **The five preprocessor stages and their order** — correct per the TURN-anchoring hazard analysis; only
  namespaces + the injected severity policy change.
- **SUBSCRIPT lexer mode existence** — the `x(i)`/`(a+b)` disambiguation genuinely needs it; we dedup its
  token bodies, not its strategy.
- **`CobolErrorStrategy`'s 19 COBOL-intent heuristics** — useful, non-duplicative; only the recogniser
  call is removed (edition diagnosis lives in the `VersionConformancePass`; the token-keyed vendor
  JSON/XML hint is hosted here).

---

## 8. Open questions for the owner

1. **JSON/XML final disposition (M2).** Confirm hard-delete of the JSON/XML grammar + the `json-generate-2014`
   version-matrix row now (this design's assumption per hard-invariant 6),
   versus keeping the dead rules quarantined behind a permanent `--enable-vendor-json` flag for a possible
   future vendor-dialect mode. Recommendation: hard-delete; re-add as a real subsystem if ever scoped.
2. **`WiseOwl.Cobol.Editions` assembly boundary (M6).** This design assumes a new lowest assembly both Frontend
   and Compiler reference. If the owner prefers to keep the registry in `WiseOwl.Cobol.Compiler` and instead
   *inject* the metadata into the frontend at parse time (avoiding a new assembly), M7's construct-id
   annotation still works — `ConstructId` is the only shared type the grammar needs; introduction editions
   are read solely by the `VersionConformancePass`. Which dependency shape?
   (DESIGN-edition-framework.md needs the same answer.)
3. **`Cst/` timing (M8) — RESOLVED (kb/Work PB2731).** M8 is paced by the binder track, and its end state is the
   DESIGN-architecture-review §8.1 boundary: extension members on the generated contexts, no wrapper façade.
4. **Generated-namespace rename timing (M3 vs G8) — RESOLVED.** The `Generated` namespace rename was brought forward
   (PHASE 01); it renames only the front-end's generated code and was independent of the legacy assembly, which is now deleted.
5. **SUBSCRIPT-mode elimination — D10 = FULLY REMOVE (§9 below is the design).** The owner ruled the SUBSCRIPT
   mode + the binder subscript re-parse are removed rather than deferred; the token-body dedup (§3.3b) is in the
   tree, and the removal itself (**§9**) is scheduled for PHASE 15 §"CUT 2.5" (it needed the legacy compiler, which
   shared the `SUB_*` grammar, deleted first — §9.3; done at Cut 2). It still needs ONE owner decision — the space-separator
   question (§9.4) — resolved before the §9.5 stages run.

---

## 9. D10 — SUBSCRIPT-mode removal (owner override): design + the one open decision

> **Status: BOTH HALVES LANDED (PHASE 15 §"CUT 2.5").** The FIRST half (kb/Work PB2113): §9.4 is resolved (Option A,
> from the spec), the SUBSCRIPT lexer mode and every `SUB_*` token are deleted, subscripts / reference modifiers /
> keyword-omitted argument lists are parse nodes, and the binder's hand-rolled splitter and captured-group readers are
> gone (§9.5 records what each stage became). The SECOND half (kb/Work PB2151, DESIGN-binder-bound-tree.md §3.9): a
> position is a typed `Position` node from the parse to the code generator. The binder reads each position's PARSE NODE
> (`PositionBinder.BindPosition`); a position it cannot read term by term binds that same node through the
> expression binder into the §2023:15.4 temporary (`StatementBinder.BindPositionTemporary`); the `subscriptExpressionFragment`
> grammar entry and its text re-parse are deleted; every offset and ordinal of the place model is a `PositionOffset`;
> and only `CodeGen.PositionRenderer` turns a position into C#. `PositionCarrierDriftTests` keeps it so. §9.3's
> entanglement cleared when PB2110 deleted the legacy tree.

### 9.1 Goal
Replace the lexer **SUBSCRIPT mode** (`CobolLexer.g4` — entered via `LPAREN` after a data-name token, emits the
`SUB_*` token family, popped by `SUB_RPAREN`) and the **flat uninterpreted stream** it feeds
(`subscriptOrRefMod : subToken*`, `CobolParserCore.g4`) — which the binder RE-PARSES by hand
(`SubscriptBinder.InterpretSubscripts` / `HasDepth0Colon` / `SplitSubscriptTokens` / `RenderSegment`, and the
~250-line recursive-descent arithmetic parser over `SUB_*` in `StatementBinder.Intrinsics.cs`) — with **real
grammar parse nodes**: a subscript list, a ref-mod, and a FUNCTION argument list parsed as `arithmeticExpression`
/ the existing `argumentList`, so the binder walks bound nodes instead of re-lexing a token soup. This kills a
whole hand-rolled parser (the biggest single simplification left in the frontend) and unifies the two arg-capture
paths (`subscriptPart` vs `inlineMethodInvocationStatement`'s `argumentList`) into one (singular-pattern).

### 9.2 Why the mode exists — the two hard constraints
The mode is not gratuitous; it solves two problems a naïve DEFAULT-mode rule reintroduces:
- **The LPAREN ambiguity.** `(` after a data-name is a subscript / ref-mod / function-argument opener; `(`
  elsewhere is arithmetic grouping. The mode disambiguates by the *preceding* token
  (`PreviousTokenCouldBeDataName` over the generated `CobolLexerWordSet.DataNameTokens` set). A grammar-level rule must recover this
  another way (the same ambiguity the `{is2023()}? inlineMethodInvocationStatement` predicate already fights).
- **⚠ Separator loss (the blocker).** DEFAULT mode `-> skip`s `WS`, and outside a function-argument region
  `FNARG_SEPARATOR`'s action skips the comma/semicolon-space separator. But ISO/IEC 1989:2023 §2023:8.3.5
  admits a **space** as a subscript / argument separator: `X (I J)` and `MAX (A B)` are legal, alongside the comma
  forms `X (I, J)`. The SUBSCRIPT mode keeps `SUB_WS` a real token so `SplitSubscriptTokens` can split
  space-separated operands. Once WS is skipped, `X(I J)` (two subscripts) and `X(I J)` is indistinguishable from a
  malformed single expression, and — worse — there is no token boundary to split on. A pure comma-only grammar
  rule cannot parse the space-separated forms.
- **⚠ Sign adjacency.** `+1` / `-15.6` (a signed literal — `SIGNED_INTEGERLIT` / `SIGNED_DECIMALLIT`, sign
  ADJACENT to the digits) vs `+ 1` / `- 1` (a *relative* subscript offset — `SUB_PLUS SUB_WS SUB_INTEGERLIT`) are
  today distinguished LEXICALLY by the presence of `SUB_WS`. With WS skipped, `I+1`, `I + 1`, and `+1` all lex
  identically, so the relative-offset-vs-signed-literal distinction and the `-15.6` fraction-drop hazard
  (`CobolLexer.g4` SIGNED_DECIMALLIT must precede SIGNED_INTEGERLIT) can no longer be re-derived from tokens alone.

### 9.3 Entanglement with the legacy compiler — CLEARED
The old **structured** subscript rules `subscriptList / subscriptEntry / subscriptQualification / relativeOffset`
(`CobolParserCore.g4`) were dead in the grammar (rooted at the unreferenced `subscriptList`), but the generated
`CobolParserCore.SubscriptEntryContext` type was still consumed by the legacy compiler's `ExpressionBinder.BindSubscriptEntry`,
so deleting the dead rules broke the legacy build (`CS0426`) and the `SUB_*` tokens were shared with the legacy path. P15 Cut 2
deleted that compiler (kb/Work PB2110), so the SUBSCRIPT machinery no longer has a second consumer and D10 is no longer
sequenced behind a deletion. The removal itself is kb/Work PB2113.

### 9.4 THE DECISION — WiseOwl COBOL preserves ISO §2023:8.3.5 space-separated lists (RESOLVED from the spec, kb/Work PB2113)
**Resolution: Option A, and the spec leaves no latitude.** §2023:8.3.5 SR1: "The COBOL character space is a separator", and
2): "The COBOL characters comma and semicolon, immediately followed by a space, are separators that may be used anywhere
the separator space is used" (`cite.py --check 8.3.5` OK, both) — so `X (I J)` is two subscripts exactly as `X (I, J)`
is, and Option B would reject legal source. §2023:8.3.3.3.2 SR2 ("If a sign is used, it shall appear as the leftmost
character of the literal") and §2023:8.7.1 (the operators "shall be preceded by a space and followed by a space") make
`X (I -1)` two subscripts and `X (I - 1)` one.
**The mechanism, as built.** No lexer MODE: the lexer's paren stack (`_parenRegions`, the mechanism the FUNCTION
argument list already had) records which open parens are LIST REGIONS — an argument list (`FNARG_LPAREN`) or a
reference's parenthesized tail (`REF_LPAREN`, typed by the same `PreviousTokenCouldBeDataName` trigger that used to push
the mode). Inside a list region the §2023:8.3.5 SR2 separator survives as `FNARG_SEPARATOR` where it is a BOUNDARY between
two items — the token before it ends an item and the character after it begins one (`CobolLexer.ListItemBoundary`,
kb/Work PB5793); after an opening parenthesis, an operator, a qualifier connective or another separator, and before a
closing parenthesis or a spaced operator, it stands where only a space can and is skipped as the space is, so
`T (, I)`, `T (I, )` and `T (I +, 1)` are `T (I)`, `T (I)` and `T (I + 1)` — and a sign that follows a separator
and touches its digits is retyped `SIGNED_INTEGERLIT` / `SIGNED_DECIMALLIT` (actions, never predicates — PB1715);
everything else is the DEFAULT vocabulary, so the grammar parses the list by juxtaposition, the shape `functionArgList`
always had. That is the "minimal WS / sign-adjacency mechanism" Option A predicted, and nothing more.
⚠ A sign-adjacent literal is retyped in ANY list region, including a group nested in one: `X ((I -1))` is now refused
(two juxtaposed operands inside a parenthesized expression, as `MAX((A -1))` always was) where the captured stream read
it as `I - 1`. The spec agrees with the refusal; no corpus program writes the shape.
The options as they were weighed:
- **Option A — spec-faithful (recommended): keep space-separated subscript/argument lists.** Then a **scoped
  WS-significance mechanism is unavoidable** (an island-grammar region, or a `WS`-non-skipping lexer predicate
  active only inside a data-name's `(...)` tail). "Full removal of the mode" then *reduces* to: **replace the flat
  uninterpreted `SUB_*` stream + the hand-rolled C# re-parsers with INTERPRETED grammar rules**, while retaining a
  minimal WS/`sign`-adjacency mechanism. This achieves the owner's REAL goal (real parse nodes, delete the ~250-line
  re-parser, unify arg capture) — it does not achieve a literal "zero lexer mechanism," because the spec forbids it.
- **Option B — narrow the language: require commas.** The mode can be fully removed, but `X(I J)` / `MAX(A B)`
  become parse errors — a **spec violation** the NIST corpus + INV-1-strong would flag. Not recommended.
- **Option C — interpret in-mode.** Keep the mode but give it real grammar rules (parse `SUB_*` structurally
  instead of the flat `subToken*`), deleting only the C# re-parsers. Smaller, but leaves the mode.

**Taken: Option A** — it honors the spec (hard-invariant 3) and still deletes the hand-rolled parsers, which is the
substance of the owner's directive: "fully remove" is "remove the uninterpreted flat stream + C# re-parse," retaining
the smallest lexer assist the spec compels.

### 9.5 Staged plan — executed as PHASE 15 §"CUT 2.5", after Cut 2 (each stage: greenfield battery + `guard.ps1` + INV-1-strong)
These D10.1–D10.5 stages ARE the PHASE-15 §"CUT 2.5" step list. Sequenced because the LPAREN mode-entry is an
all-or-nothing decision — the interpreted rules cannot coexist with the live mode, so the mode flips as the last grammar
step (D10.5), and (per §9.3) that flip requires the legacy tree already deleted — which is why the whole sub-track runs
AFTER PHASE 15 Cut 2 (§9.3 resolved). By the time D10.5 runs, the legacy `guard.sh`/353-MATCH net is itself retired, so
the verification metric is the greenfield `guard.ps1` + the D10.1 corpus + INV-1-strong.
- **D10.1** — this design note (done) + the §9.4 decision + a NEW characterization/conformance corpus exercising
  every enumerated form (multi-subscript space/comma lists, relative offsets, signed literals, ref-mod, qualified
  subscripts, nested FUNCTION args, string/national/boolean args, `table(ALL)`) captured BEFORE the change.
- **D10.2** — converge ALL ref-mod onto the existing DEFAULT-mode `refModPart` path; delete the ref-mod branch of
  `InterpretSubscripts`.
- **D10.3** — introduce the interpreted subscript grammar rule (per §9.4's answer) + rewrite
  `ReferenceResolver`'s subscript interpreters over real nodes.
- **D10.4** — MOSTLY PRE-EMPTED by P7 Step 12 (FUNCTION arguments already parse as real trees via
  `functionArgList` + the lexer's FUNCTION suppression / `SIGNED_*` twins / `FNARG_SEPARATOR`; the recursive-descent
  `SUB_*` parser is deleted; Udf/keyword-omitted route through ONE `BindArgOperand`). Residual: reunify
  `functionArgList` with `argumentList`, and re-home the keyword-omitted D2 fragment re-parse onto D10.3's
  interpreted subscripts.
- **D10.5** — delete the SUBSCRIPT-mode block + the `LPAREN` entry action + `PreviousTokenCouldBeDataName` +
  reconcile the Group-A drift test (the `subscriptTrigger` column goes dead) — **gated on §9.3** (legacy retirement
  / G8 coordination, since `SUB_*`/`SubscriptEntryContext` are legacy-shared).

**Metric:** token equivalence is NOT the goal (tokens change by design) — prove OUTPUT/behavior equivalence via the
D10.1 corpus + greenfield battery + FULL legacy guard 353 MATCH + INV-1-strong 349/349 at every stage.

**As executed (kb/Work PB2113, one change set — the stages could not land apart, because the mode flip is
all-or-nothing):**
- **D10.1** — §9.4 resolved above; the corpus is `85/pb2113_subscript_list_separators` (space / comma / semicolon lists,
  literals, qualified and relative subscripts, index-name ± integer, a list across a line end, ref-mod `(a:b)`/`(a:)`,
  a subscript then a ref-mod, space-separated and sign-adjacent arguments), `2002/pb2113_subscript_expressions_and_arguments`
  (Annex D.3.5.3's two examples, sign adjacency in a subscript list, keyword-omitted arguments with all three separators,
  nested FUNCTION and keyword-omitted calls inside a subscript, a keyword-omitted result's ref-mod, `table(ALL)`) and
  `negative/pb2113-keyword-omitted-arguments-85`. Every line produced the same output on the pre-change compiler.
- **D10.2** — `refModPart` takes `REF_LPAREN` (a ref-mod straight after a name) beside `LPAREN` / `FNARG_LPAREN`, and
  `refModSpec`'s leftmost position is optional so `X (:2)` still reaches its named refusal (COBOL2876). Each position is the
  superset `functionArgument`, the operand a subscript item takes, so a position that is not an arithmetic expression
  (`X ("A" : 1)`) reaches its named refusal too (COBOL2363, kb/Work PB1030) instead of a raw parse error. One
  carrier, one `RefModBinder.ReadRefMod`.
- **D10.3** — `subscriptPart : REF_LPAREN subscriptList? REF_RPAREN`, `subscriptList : subscriptItem ((FNARG_SEPARATOR |
  COMMA)? subscriptItem)*`, `subscriptItem : ALL | functionArgument` (the superset: the same paren carries a keyword-omitted
  argument list; a bare COMMA parses so SeparatorRule names it, COBOL2631). `WrittenListReader.SegmentsOf` takes one
  token segment per item and applies PB136's declaration-informed cut on the TREE (a dataReference at the item's own
  level whose name cannot be subscripted gives its paren to a new subscript). Each segment carries its parse node, which
  the second half's position walk reads (kb/Work PB2151). The cut is ONE list reader shared with the argument lists
  (`WrittenListReader.GiveAwayClosingList`, kb/Work PB5781), and the paren it gives away is marked on the parse node
  (`SubscriptPartOwnership.GiveToNextItem`) so every reader of the reference agrees (DESIGN-binder-bound-tree.md §3.9.2).
- **D10.4** — the keyword-omitted channel binds the parsed `functionArgument` items (`IntrinsicBinder.ArgumentsOf`);
  `FunctionArgFragment`, `functionArgListFragment` and the lexer's `PrimeFunctionArgs` are deleted. The
  `functionArgList` / `argumentList` reunification is kb/Work PB2114's.
- **D10.5** — the `mode SUBSCRIPT` block, `SUB_DEBUG_LINE` (a debugging line inside a subscript is now lexed like any
  other, behind the DEFAULT `DEBUG_LINE` marker) and the dead structured rules are deleted. ⚠ CORRECTED: under Option A
  `PreviousTokenCouldBeDataName` and the `cobol-words.json` `subscriptTrigger` column do NOT go dead — they type the
  reference paren.
- **Side effect, spec-correct:** a subscript's arithmetic is now an ordinary `arithmeticExpression` node, so the
  `ExpressionFormationPass` screens reach it — §2023:8.8.1.2 Table 3's (unary, unary) cell in `X (- - 2)` is refused
  (kb/Work PB1968).
