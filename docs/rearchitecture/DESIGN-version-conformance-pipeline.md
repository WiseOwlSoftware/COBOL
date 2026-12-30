# DESIGN — Version-Conformance Pipeline (superset parse · bind · one gating pass)

> **STATUS: DESIGN — ✅ IMPLEMENTED.** The two-arm `VersionConformancePass` is the edition gate; the gates that
> stand outside it, each through the same `ConstructRegistry.Check`, are the ledger of §1.1.
> How Wise Owl COBOL enforces edition (85 / 2002 / 2014 / 2023) conformance. The gating pass runs **post-bind** as a
> two-arm walk — one arm over the bound tree (semantic gates), one over the raw parse tree (syntactic gates + the
> §2023:8.9 reserved-word funnel); version *identity* is recovered by the pass itself (bound-node type/attribute or
> parse-tree re-recognition — no `.Syntax` back-reference, no grammar annotation), while version *numbers* stay
> single-sourced in `constructs/`. This doc is the canonical design for the
> version-conformance pipeline; the version-gating
> *framework* primitives (`EditionInfo`, `IDiagnosticSink`, `ConstructRegistry`, `constructs/`) remain owned by
> [`DESIGN-edition-framework.md`](DESIGN-edition-framework.md). Cross-refs: [`DESIGN-frontend-grammar.md`](DESIGN-frontend-grammar.md),
> [`DESIGN-binder-bound-tree.md`](DESIGN-binder-bound-tree.md). SSOT for settled invariants stays `docs/DESIGN.md`.

> **TWO-ARM ARCHITECTURE (the load-bearing invariant).** NO `.Syntax`/raw parse context is added to any bound node
> — the bound tree's invariant STANDS. The pass (`VersionConformancePass.cs`) is **TWO-ARM**:
> (1) a BOUND-tree arm that re-identifies gates by bound-node TYPE or a resolved semantic ATTRIBUTE (the
> genuinely-semantic gates — MOVE-category, the USAGE/PICTURE-category and pointer-conditioned gates, and the
> DATA/PICTURE/OO attribute gates over every source-declared item); (2) a **presence-based PARSE-tree arm**
> (`ConformanceWalk`, over `GroupBindContext.Tree`, running AFTER bind so a construct's semantic errors also accumulate) for
> the SYNTACTIC introduction/removal/phrase/expression/literal gates + the §2023:8.9 reserved-word funnel. **WHY the split:** an INTRODUCTION/removal gate must fire on the construct's
> syntactic RECOGNITION, NOT its bound node — a bound-arm gate silently DROPS the 0900 whenever a below-edition
> construct ALSO has a semantic error (it binds to `BoundUnsupported`/`BoundNop`, so the distinctive node is never
> produced).

## 0. Design rationale

Edition conformance is **one concern with one owner** — so it is one mechanism with clean, error-gated phase
boundaries, not logic spread across the grammar, the binder, and a post-hoc recogniser. Four fragmentation anti-patterns
this design rules out, each a way version gating decays if it is *not* a single post-bind pass:

| Anti-pattern | Why it fails |
| --- | --- |
| A post-hoc reverse-signature *recogniser* that re-diagnoses a failed parse | It *guesses* a construct's identity from token/rule/adjacency signatures — inherently heuristic; it mis-fires on legitimate §2023:8.9 user words + garbled syntax. |
| Edition `{isYYYY()}?` *predicates* scattered through the grammar | Gating logic duplicated per rule instead of one version table; and a bare predicate can only fail to a generic parse error, never name the required edition. (Four physical per-edition grammars are worse — ~95% duplicated and still unable to say "requires COBOL-2002" without cross-referencing a newer grammar.) |
| `ConstructRegistry.Check` calls *embedded in the binder* | Couples version conformance to name/type binding; no single place owns the policy. |
| Gating discovered *during* code emission (bind and emit fused) | Codegen runs on an errored tree and the output is discarded — wasted work and a phase-boundary violation. |

The single mechanism defined below — **superset parse + construct identity recovered by the pass +
one two-arm `VersionConformancePass` (post-bind) + emit-if-clean** — is the direct answer to
all four (`feedback_one_mechanism_per_job`: one canonical mechanism per job, with error-gated phase boundaries).

## 1. Target architecture

```
  superset parse        grammar recognizes the UNION of all editions; NO edition {isYYYY()}? gates
        │               (a parse-time edition read survives ONLY where the edition decides how the words
        │                read — §2.3).
        │               construct IDENTITY is recovered later, by the pass's parse-tree arm (§2.2).
        ▼
     Bind               Produces the BoundProgram. Its edition gates and its edition-dependent reads are the
        │               §1.1 ledger, and no other.
        │               NO bound node carries a `.Syntax`/parse back-reference (the BoundTree invariant).
        │               (No separate bind halt: the driver's ONE post-pass HasErrors gate covers both phases —
        │                bind + pass diagnostics ACCUMULATE, so a below-edition construct with a semantic error
        │                surfaces both.)
        ▼
  VersionConformancePass   ONE dedicated post-bind pass, in TWO arms. The owner of edition gating outside the §1.1 ledger:
        │                  · syntactic gates → the parse-tree arm re-recognizes the construct → Check
        │                  · semantic gates  → inspect the resolved bound fact (is-group, operand-shape) → Check
        │                  strict: reject (COBOL0900/0902/0903).  permissive: accept-inert / warn.
        │               ── HALT if the pass produced errors ──   ← "no codegen on compile errors"
        ▼
     Emit               PURE codegen from a VALID bound tree. No diagnostics possible here except an ICE.
        ▼
     Roslyn
```

The pass is **table-driven** from `constructs/`/`ConstructRegistry` (already the single version table) and is trivially testable in isolation: feed it a bound tree + an `EditionInfo`, assert the diagnostics — no binder, no emitter.

### 1.1 The gating-exception ledger (what stands outside the pass)

The binder makes NO hardcoded-year gating decision of its own, and every gate it asks goes through the one funnel,
`ConstructRegistry.Check`, over a `constructs/` row with its negative witness in the version matrix. A gate belongs to the pass
unless it is of one of these kinds:

1. **A gate on a fact that the bind resolves and the bound tree does not carry on.** The parse has one shape for two constructs, and what
   separates them is known where the binder resolves the operand:
   - a user-defined function against an intrinsic one: only the repository-resolved name set separates them (`UdfBinder`), and it fires
     on recognition, before operand binding;
   - an argument form of one intrinsic function: `ExceptionFileBinder`, `LengthBinder`, `LocaleFunctionBinder`, `NumvalCBinder`,
     `IntrinsicBinder` (a numeric function as an arithmetic operand);
   - the screen format of ACCEPT, DISPLAY and SET against the device format: `AcceptDisplayBinder`, `SetBinder`;
   - what an operand names: `CallArgumentSpellings`, `AddressIdentifierBinder`, `ClassConditionBinder`, `SetIndexBinder`,
     `WhenPhraseBinder`, `SubscriptBinder`, `NameResolution` (a qualified index-name), `SpecialNamesBinder` (an alphabet's range);
   - the data description: an implied PICTURE (`SynthesizeImpliedPicturesPass`), the SIGN clause of a report entry and of a group
     (`DataBinder.SignClause`, `CheckSignClausesPass`), a numeric literal as the VALUE of a numeric-edited item (`ValueLiteralScreen`);
   - a figurative constant associated with a receiving item (`FigurativeAssociation`, one body that the binder and the pass both ask).
2. **Catalog-driven per-NAME windows** — version facts that live in their OWN tables, not the construct catalogue: the
   D8 intrinsic IntroducedIn/RemovedIn windows (`IntrinsicCatalog`, COBOL1502/1503, + the bespoke TRIM
   argument-2 window of `TrimBinder`), the `ExceptionCatalog` EC-name windows (COBOL0878 — EcBinder, the USE
   F3 name loop, `>>TURN`) with the obsolete designation of the VALIDATE facility's names (row ec-validate-names-2002, COBOL0903 at
   2023), which `EcNameResolution.Advise` checks at the same name, and the §2023:8.3.3.3.2 / §2023:13.18.40 digit caps (`EditionContext.CheckDigitCapacity`, 0801/0802 —
   `EditionInfo.MaxDigits` is the table; §2023:8.3.3.3.2 caps fixed-point literals at 1–31 digits and §2023:13.18.40.3 SR14
   caps a numeric/fixed-point-numeric-edited item's PICTURE digit positions at 1–31).
3. **A BEHAVIORAL edition read** (it selects semantics for a VALID program, or the form of a rule that every edition has): asked by name,
   `DialectBehaviors.IsActive` or a named property of `EditionInfo` (§2.4.3). Three decide how a name is routed: the <2002
   keyword-omitted FUNCTION (`IntrinsicBinder` — §2023:8.4.3.2.3 SR2 routing is inert below
   2002), the <2002 program-prototype-name (`CallTargetResolver.ProgramPrototypeNamesExist`,
   row program-prototype-name-2002: below 2002 a bare word after CALL or CANCEL is identifier-1, never §2023:14.9.4.2
   Format 2's bracket-omitted spelling, and the same read is what judges a CALL's argument spellings up front), and the ≥2002 MOVE CORRESPONDING pair-selection window (`CorrespondingBinder` — the
   Table-16 NE row).
4. **The bind-time `Check` for SYNCHRONIZED on a group item** (`DataBinder.GateSynchronizedGroup`, row
   sync-on-group-2023; asked of every group entry that WROTE the clause, a TYPEDEF's included): a group/elementary distinction the parse tree does not carry — whether the entry HAS
   subordinates is known only once the hierarchy is resolved — so this introduction fires at bind, through the
   canonical `ConstructRegistry.Check` funnel like every other. It is an ERROR ON BOTH AXES: there is no site where an introduction is
   lenient (`EditionSeverityPolicy.For(NotYetIntroduced) => Error`).

The front end asks the same funnel for what the parser never sees as a tree: the directives (§2.4.2), COPY and REPLACE, the reference
format, and the literal, word-character and operator screens it shares with the directive stage. No comparison of the edition's year
stands in `Binding/**` at all (§2.4.3).

**The introduction axis is tested, not documented-and-hoped.**
`VersionMatrixTests.IntroducedConstruct_IsRejectedUnderPermissive` runs every active row × every edition below
its `introducedIn` under `--permissive` and requires a rejection. The §2023:8.9 reserved-word arm
COMPUTES its verdict from the word's own reservation interval
(`ReservedWordSet.UserWordVerdictAt`): a spelling an edition took away is the migration case, a spelling reserved
at the target edition and at every edition before it never was a user word there.

## 2. Mechanisms

### 2.1 Superset parse
Every construct parses at every `--std`: no grammar alternative is closed by an edition. A predicate reads the edition only where the
edition decides how the words read (§2.3), never a reverse guess after a failed parse. This is the standard multi-version
model (Roslyn `LanguageVersion`, Clang/GCC `-std=`): parse a permissive superset, enforce the language level in a
later phase.

### 2.2 Construct identity (recovered by the pass, not stamped in the grammar)
So the pass can gate without the grammar carrying any edition facts, it recovers each construct's identity itself,
after parsing — never by a grammar action or a side table keyed on the parse node:

- **Syntactic gates → the parse-tree arm re-recognizes the construct.** The `ConformanceWalk` visitor descends the raw
  compilation unit and, at each version-gated grammar rule, recognizes the construct from its OWN parse context (its
  rule type and tokens) and routes it through the one `Check`. Superset parsing (§2.1) is what makes this reliable:
  with the alternative not edition-gated, the rule is matched **deterministically**, so the parse node is
  present exactly when the construct is genuinely present. No hoisted `{…}?` gating predicate is needed — such a
  predicate is evaluated *speculatively* by ANTLR during failing prediction, as is a grammar action that would stamp the
  identity; recognition here happens post-parse over a fully-built tree.
- **The pass names the construct-ID, the table owns the version number.** A gate says only *"this node is
  `RaisingClause2002`"*; `constructs/`/`ConstructRegistry` remains the sole owner of *"that construct requires 2002 /
  was removed at 2023."* No version facts in two places → no drift. The parse (or bound) shape says *what*, the table
  says *which edition*.
- **Semantic gates → the bound-tree arm keys on the resolved fact.** Where the identity is a RESOLVED bound
  attribute — a MOVE's source × receiver picture, an item's USAGE / PICTURE category, the operand USAGE that
  separates `SET × UP BY n`'s index form from its pointer form, the resolved category that re-routes a generic
  `SET a TO b` onto Format 5 or Format 16 — rather than mere presence, the bound-tree arm switches on the bound
  node instead.
- **The test is "WHICH RESOLVED FACT?", and a self-identifying bound-node TYPE is NOT an answer.** `BoundKeyedStart.Mode`,
  `BoundKeyedStart.Length`, the READ nodes' `Kind` and `AdvancingOnLock`, and `BoundInvoke` are all
  self-identifying, and all five are assigned from a PARSE fact and nothing else — so a bound-tree home would buy
  no precision and would cost the diagnostic on every path that returns `BoundUnsupported`/`BoundNop` before the node
  exists: `START NOSUCHF FIRST` at `--std 85` would name COBOL1639 and no edition; so would `START SDF FIRST` on an
  SD, `START IXF KEY = NOSUCHK WITH LENGTH 3`, `READ NOSUCHF PREVIOUS ADVANCING ON LOCK` (two phrases at once)
  and `INVOKE NOSUCHO "M1"`. A gate belongs on the bound arm only when NO parse rule identifies the construct;
  everything else fires on recognition. Every bound-arm construct names the resolved fact it needs
  (`EditionGateArmDriftTests`).

### 2.3 Forward-detection (only where disambiguation is load-bearing)
Two phrases cannot be parsed the same way at every edition without mis-parsing a valid below-edition program: the RETRY phrase of
OPEN, which stands before the file-names, and the LOCATION phrase of the exception-checking PERFORM, where `PERFORM LOCATION` may name a
procedure. Their predicates (`EditionWordPredicates`) are true where the edition has the phrase **and** below it where the program does not
declare the word as a name of its own. The construct is then *recognized* (not mis-parsed as user names), so
the **same** conformance pass emits the exact diagnostic. Forward-detection is not a parallel diagnostic path — it only
steers the parse so the single pass can do the diagnosing. The other edition reads of the grammar's predicates decide a word's
§2023:8.9 status: a word the edition does not reserve stays a user-defined word there. The remaining predicates
(`boolExprAhead()`, `whenOperandAhead()` and their siblings in `LookaheadPredicates`) read tokens and no edition: `boolExprAhead()` is what
keeps `IF B-AND = 5` with `01 B-AND PIC 9` a relation condition at `--std 85`.

The OPEN site's predicate is `{retryPhraseHere()}?`: true where the edition has the phrase (the `retry-phrase-2002` construct row), and
below 2002 where the program does not declare `RETRY`. Consequences:
- `OPEN INPUT RETRY FOREVER.` with files named RETRY and FOREVER stays a two-file-name list at 85;
- `OPEN INPUT RETRY N TIMES F.` and `OPEN INPUT RETRY FOREVER F.` in a program that declares no RETRY are the phrase, refused by its
  edition (COBOL0900): the name reading could only be an unresolvable reference.

The other RETRY sites name their file BEFORE the phrase, so they carry no ambiguity: the parse-tree arm gates every RETRY phrase on
recognition (`IoConstructGate.CheckRetryPhrase` → `Check(RetryPhrase2002)`).

### 2.4 The VersionConformancePass
- Input: the bound run unit (`GroupBindContext` — the bound programs + their raw parse `Tree`) + the target
  `EditionInfo` + an `IDiagnosticSink`. Output: diagnostics; no tree mutation in strict mode. In **permissive** mode
  it applies the accept-inert policy (warn, and where a removed construct has no emit path, elide it) — the natural
  home for the migration-mode "filtering."
- The parse-tree arm re-recognizes each syntactic construct and calls `ConstructRegistry.Check(edition, sink, id,
  where)`; the bound-tree arm computes the resolved fact from the bound node for the semantically-conditioned gates
  and Checks. Both funnel through the one `Check`.
- The §2023:8.9 reserved-word funnel is the parse arm's `CobolWordGate.CheckCobolWord` (§3).

- **The gate's message stands alone**. The binder binds a construct as the edition that has it does, so the rules of that edition are asked of it too. When every report of the group is
  made, `EditionContext.WithdrawReportsBehindAGate` withdraws an error that cites only rules of other editions (`EditionInfo.CitesOnlyOtherEditions`) and stands in the same entry, statement or
  sentence as a gate's error (`Diagnostic.RefusedByGate`). Three reports stand: one by a rule of the edition compiled, one that says Wise Owl COBOL does not provide a facility
  (`Diagnostic.StatesNotProvided`), and every report of a removed construct that `--permissive` accepts, whose gate only warns. A new rule needs nothing for this but a citation of the editions that have it.
  A function the edition lacks is asked none of its argument rules (`IntrinsicAvailability.Refuses`).

#### 2.4.1 The SIBLING passes — what does NOT belong in VersionConformancePass

`VersionConformancePass` owns **edition gating**, and its charter ("the two arms are disjoint: a `Check` for any one
construct fires from EXACTLY one arm") describes construct edition checks. Sibling passes run in
`ValidationSchedule` (`Screen` before the bind, `Run` after it), each on an axis orthogonal to editions. None is a bolt-on, and the reason is the same every time:
folding an orthogonal rule into the edition pass silently widens a charter that other decisions depend on.

| Pass | Axis | Severity | Keyed on | Runs |
|---|---|---|---|---|
| `FlagConformancePass` | migration flagging (§2023:7.3.14 FLAG-02 / §2023:7.3.15 FLAG-14) | always Warning | the user's `>>FLAG` directive state, regardless of `--std` | post-bind |
| `ExpressionFormationPass` | non-edition SYNTAX-RULE conformance (§2023:8.8.1.2 Table 3, §2023:8.8.2 Table 4; the identifier's suffix order, §2023:8.4.2.3.2 / §2023:8.4.3.1.2 Format 3 — COBOL2776) | Error | the parse tree alone — no edition, no directive state | post-bind |
| `LiteralScreen` (a frontend body, `Frontend/Parsing`; `ValidationSchedule` runs it on each text's tree, and the conditional-compilation stage's fragment funnels on each directive operand's tree — lexed apart from the unit — with the edition gates of a literal's format only in a compiled branch) | a LITERAL's own syntax rules (§2023:8.3.3.2.3 SR1/SR5/SR6, §2023:8.3.3.4.3 SR1/SR2/SR3, §2023:8.3.3.5.3 SR1/SR4/SR5 — length ≤ 8,191 positions of its class from COBOL-2014 and ≤ 160 below it — the edition-keyed bound `CobolLiteral.MaxPositions`, COBOL0814; content repertoire of the prefixed formats, COBOL2630; hexadecimal grouping, COBOL1635; and §2023:8.3.3.3.2 SR2, a numeric literal's sign abutting its digits, COBOL2155); and the edition gates of a literal's FORMAT (`GateFormat`, COBOL0900): `X"…"` (hex-alphanumeric-literal-2002), the national `N"…"`/`NX"…"` and boolean `B"…"`/`BX"…"` literals (national-data-2002, boolean-data-2002: position-blind: a statement-scoped version-pass arm would let a VALUE OF, level-88 or SPECIAL-NAMES literal through), the zero-length literal and the floating-point literal | Error | every literal TOKEN of the raw tree, and every `signedNumericLiteral` / `signedIntegerLiteral` node that carries a sign (a plain walk, not a visitor, so no override can hide a literal; `LiteralScreenDriftTests` derives the token set from the lexer) | post-bind |
| `ClosedFormatPass` | a CLOSED general format's residue (§2023:4.2.2 — every error production, `unrecognizedClause` or `unrecognizedDataClause`, the grammar reached, COBOL1941/1970/1971, named by its format and § from `ClosedFormats.ByContext`) | Error | the parse tree alone, at every edition and strictness | post-bind; over the recovered tree where the front end reported an error (`FaultedSourceScreens`) |
| `LevelNumberPass` | the level-number's own syntax rules (§2023:13.18.33.3 SR2/4/5/6, §2023:13.18.33.4 GR2, §2023:13.16.3 SR1/SR2) | Error | the parse tree alone — the entry's SECTION ancestry and its BODY | **pre-bind** |

**`LevelNumberPass` is the one that runs FIRST, and deliberately.** The others consume the bound model or sit
with the edition pass by convention; this one reads a token, the section the entry is in, and the shape of the
entry body, and needs nothing binding produces. Screening before the binder matters because a level-number outside
its permitted set makes the storage tree it heads meaningless: `78 K VALUE 5.` would bind as a memberless GROUP nested
under whatever entry preceded it, every later reference would mis-qualify and the real fault would surface as a RUN-time
`NotImplementedCobolFeatureException`. Running first gives one diagnostic at the entry instead, and
makes it impossible for a bind-time failure on the malformed structure to preempt the diagnostic that explains it.

**The raw-tree screens share ONE walk.** A walk of the generated visitor costs a generic-virtual `Accept`, a base
`VisitXxx` virtual and the cursor's push and pop per rule node, so seven or more whole-tree walks per text would be costly.
`FusedRuleWalk` (`Binding/FusedRuleWalk.cs`, in the binding layer beside `EditionContext`, whose lanes it fills, so the driver and the screens both depend down on it) walks a text ONCE for every screen that is independent of the others and of the binder:
each screen is an `IRuleWalkParticipant` that registers handlers by context type (`On<T>`), for every rule (`OnEveryRule`) or for every
terminal (`OnTerminal`); a handler returns `false` to prune its own screen's subtree. Two fused walks remain, each over independent
screens only:

| Walk | Screens, in the order their diagnostics are reported | Why it sits where it does |
|---|---|---|
| pre-bind, the written tree | `LevelNumberPass`, `AreaPlacementPass` (1985), `IntegerOperandPass`, `ProcedureFormatPass` | pure syntax rules that must precede the binder (above); the area pass's head collection and token screen are one pre-order walk, because a head is registered when its node is entered, before any token it concerns |
| post-bind, every text of the group | `ExpressionFormationPass`, `ClosedFormatPass` | pure syntax rules over `GroupBindContext.Texts`, which exists only once the OO expansions have bound |

**Diagnostic order is preserved, not assumed.** Interleaving the screens in one walk would reorder the log, so each screen reports into a
lane of its own (`EditionContext.DeferTo`, with the cursor each diagnostic was reported at) and `ValidationSchedule` replays the lanes
(`EditionContext.Replay`) at the place each separate walk would report, with the screens that are not rule walks (the literal and
word-character token screens) between them.

**What stays a separate walk, and why.** `VersionConformancePass` is the group tail's terminal pass: it reads the bound model through
the tail's state and orders its gates after every other tail pass, so it cannot move into either fused walk without
reordering the gate. `FlagConformancePass` follows it and is a no-op without a `>>FLAG` directive. `LiteralScreen` and
`WordCharacterScreen` scan tokens through their own explicit stack and sit between the lanes. `EndMarkerPass`,
`CommentLinePlacementPass` and `DirectivePlacementPass` read unit headers and directive sites and never walk the tree.
`CommentLinePlacementPass` is COBOL-85's placement of comment lines (§1985:IV.7.2.4 p1): a comment line before a unit's
IDENTIFICATION DIVISION header is the accepted nonstandard extension `comment-line-before-identification-header`, named under
`--flag-extensions` from the logical conversion's record of each physical line (`FixedFormAreas.KindAt`), because a comment
line is no token; the register row's `StandardFrom` (2002) makes it silent from COBOL-2002 on.

**Two axes, one pass, two codes.** A level-number is constrained twice over and the constraints are independent:
by the SECTION its entry lives in (§2023:13.18.33.3 — four *different* sets; 77 is legal in working-storage and illegal
in a record area) and by the general FORMAT the entry is written in (§2023:13.18.33.4 GR2's "may be used only as
described by …" plus §2023:13.16.3 SR1/SR2). `COBOL1746` reports the first, `COBOL1747` the second, because the
user action differs: one says the level-number may not appear here at all, the other says the level-number is fine
but the entry under it is not the format it requires. The FORMAT is read from the entry BODY and never from the
level-number — deciding it from the level would make GR2b and GR2c vacuous — so the level-number selects which
check runs and the body only answers it. `05 R RENAMES A THRU B.` is the case the format axis catches and the
section axis cannot: its level is perfectly in range.

**The arm list is DERIVED, not remembered.** Four grammar rules spell a `levelNumber` — `dataDescriptionEntry`,
`reportGroupEntry`, the report section's `constantEntry`, `screenDescriptionEntry` — and they reach different
binders. A per-binder check would be one copy of one rule per binder with the next
site guaranteed to be forgotten. `LevelNumberRules.Classify` names every rule that spells a level-number and every section that hosts a data
description entry.

**Why the formation tables cannot be edition-gated.** They have no `introducedIn`: the (unary, unary) and
(B-NOT, B-NOT) pairs are invalid in 1985, 2002, 2014 and 2023 alike. There is no `constructs/` row to write and
no `Check` to make.

**And no dialect arm exists either** — this is the part worth recording, because the contrary assumption is the
natural one. The two-axes model gates LENIENCIES, but `--permissive` softens exactly one verdict:
`EditionSeverityPolicy.For` maps `ConstructAvailability.Removed` to Warning and nothing else. An invalid symbol
pair was never legal at any edition, so it is not a removed construct, and a `--permissive` arm here would be a
flag nothing could ever set.

The RULE itself lives in the frontend (`ArithmeticFormationRules`), not in the pass, because the compile-time
expression evaluator applies the same rule during compiler-directive processing — before any compiler pass exists.
The pass is the compiler's invocation of it, once per parse tree; `CompileTimeExpressionEvaluator` is the other
consumer. This is the `BooleanExpressionResolver` pattern: one frontend rule, consumer-generic, so the three
evaluating arms (`ArithmeticExpressionBinder.BindExprCore`, `EvalArith`, and `SoleNumericLiteral`) cannot drift apart.

#### 2.4.2 The ONE gate site that runs BEFORE the pipeline — compiler directives (§2023:7.3)

`VersionConformancePass` gates constructs the parser produced a tree for. A **compiler directive never becomes a
tree**: ISO §2023:7.2 consumes it in the text-manipulation stage, so by the time any pass exists the line is a blank.
Its edition gate therefore cannot live in the pass, and the disjointness charter above extends to say **exactly
where it does live: `TextManipulationRun`, at the single point it recognizes a `>>` word.** That one
site covers the whole §2023:7.3 family — the directives it consumes, the ones a downstream stage owns
(`TextStages.LeftDirectives`), and the conditional-compilation directives its own switch handles — because §2023:7.3.2
gives them ONE general format (`>>compiler-instruction`) and §2023:7.3.3 SR6 opens compiler-instruction with ONE
compiler-directive word (§2023:8.12). It calls the same `ConstructRegistry.Check` funnel and the same
`EditionSeverityPolicy`, so the codes are the pass's codes: COBOL0900 below the introducing edition,
COBOL0902 at a removing one, COBOL0903 at an obsoleting one.

**The roster is derived, and that is the load-bearing part.** `constructs/` rows carry a `directiveWords`
column; `CompilerDirectiveCatalog` (`WiseOwl.Cobol.Editions`) inverts it into the word → row map the stage consults.
Adding a directive is ONE row plus `pwsh scripts/gen-constructs.ps1` — the word becomes recognized, its edition
becomes enforced, and the version matrix compiles its `source` at all four editions, in one change.

**The same site asks the OPERAND question, off the same row**. §2023:7.3.3 SR6 composes
compiler-instruction "as specified in the syntax of each directive", so "may this word head a `>>` line at this
edition" and "may these words follow it" are two questions with one answer each per directive; the second is the
row's `directiveOperand` column, and `CompilerDirectiveCatalog.CheckOperand` is its ONE producer —
**COBOL1911** for the whole family. The column is a TOTAL partition, enforced by the generator: `words` (a closed set from the printed general format — with the optional
words, whether the choice may be omitted, whether a catalogued directive-name or a user-defined word is
admissible), `text` (the content is not checked, and the citation says by WHOSE decision — §2023:7.3.19.3 SR2 for
PAGE's comment-text-1), or `stage` (a named downstream stage parses it: TURN, the four FLAG directives, COBOL-WORDS, and the
driver's own operands: DEFINE, EVALUATE and IF's expressions, DISPLAY's). ⛔ Whether the choice is omissible is read off the
PRINTED UNDERLINING, never the braces: §2023:7.3.24.2 underlines FIXED and FREE so `>>SOURCE FORMAT` alone is
malformed, while §2023:7.3.17.2/§2023:7.3.18.2/§2023:7.3.21.2/§2023:7.3.23.2 leave `ON` un-underlined, so a bare `>>LEAP-SECOND` is
conforming (§2023:5.2.3). The rule is written once, in the driver: written per stage it would miss the directives the driver itself
consumes, and `>>SOURCE FORMAT UNKNOWN`, `>>LISTING GARBAGE` and `>>PUSH GARBAGE` would compile in silence. WHERE a directive may stand
is the row's `directivePlacement` column, judged by `DirectivePlacementPass` (COBOL2652).

**And the directive LINE has one parse.** `CompilerDirectiveLine` (`WiseOwl.Cobol.Editions`) owns the indicator with
its optional following space (§2023:7.3.3 SR5), the directive word, and the operand with a §2023:7.3.3 SR3/SR4 inline
comment removed (quote-aware, so the `*>` inside `>>DISPLAY "a *> b"` is data). Every stage calls it. ⛔ A trailing PERIOD is not tolerated on any directive: SR3/SR4 admit spaces
and an inline comment and nothing else.

No stage below the driver asks an edition question of a directive word, so none has a code of its own for it; the PROPAGATE and
REF-MOD-ZERO-LENGTH stages have no diagnostic channel and report nothing at all.

**`>>SOURCE FORMAT` is the documented exception, and there is exactly one — and it is gated by the driver like its
siblings.** `LogicalLineConverter` consumes the line wherever the edition has compiler directives
(`EditionInfo.HasCompilerDirectives`, 2002 on) — it must, because the following segment's reference format depends on
it — and there it carries the OPERAND check (COBOL1911, `OnSourceFormatDirective`), keyed on
`Constructs.SourceFormatDirective2002`; it recognizes the directive by its WORD, so a malformed operand is diagnosed
and the line still consumed (the reference format in effect carries on unchanged, because the directive selected none).
At an edition without directives (`--std 85`) `FormatSegments` recognizes NO directive line (a `>>`
line is ordinary text there, so pseudo-text may begin with one), the line reaches the conditional-compilation driver,
and the driver emits the introduction gate (COBOL0900) and the operand check as for every other directive word. The
COBOL0900 edge is therefore asked in ONE place, the driver; `OnSourceFormatDirective` never gates at 85 because it is
not reached there, and exempting SOURCE from the driver gate would reintroduce an under-rejection. The roster is the
`#### 7.3.N <WORD> directive` headings of `specs/ISO_COBOL_2023.md`; each row cites its own clause, and every recognized word is
rejected at 85.

#### 2.4.3 A RULE that differs by edition: asked by name, never an inline year

This pass gates a CONSTRUCT an edition lacks (a `tests/version-matrix/constructs/` row, COBOL0900). A rule that every
edition has but words differently (a syntax screen of the 1985 Report Writer, a comparison's arithmetic, a size rule
that 2002 made a general rule) is asked where the binder or emitter applies it. Where the edge is one of what a valid program DOES
it lives in the BEHAVIOUR register: a member of `WiseOwl.Cobol.Runtime.Control.DialectBehavior` (its row in `DialectBehaviors`: the edition it changed in,
the new and old edges' citations, a title) asked through the one predicate `DialectBehaviors.IsActive`, with its
`docs/VERSION_CHANGE_REFERENCE.md` row (Table 1 for 2014 to 2023, Table 7 for earlier windows; both edges quoted,
`cite.py --check`; the `<!-- behavior:id -->` anchor). Any other rule (what a syntax rule requires of the program, a size, the place of
a paragraph) is a named property of `EditionInfo`, in its file by area (`EditionInfo.Source.cs`, `.DataDivision.cs`, `.Files.cs`,
`.Procedure.cs`), which cites the text of each side. Two sites that ask one question read one name. A
site never writes `Edition.DialectLevel < 2002`, `edition.Year >= 2014`, a switch arm `< 2002 =>` or `Year is 2002`: `EditionComparisonAnalyzer`
(WOCA0010, `src/WiseOwl.Cobol.Analyzers`) makes one a build error outside the `WiseOwl.Cobol.Editions` assembly, generated code and the run time's two
deciders, `DialectBehaviors` and `IsoCitations`. A row that carries the edition it begins in asks `EditionWindow.IsInForceAt`. A move is behaviour-neutral by construction when the member's `ChangedIn` is
the year the site compared with; a window that is not one edge (`is2023 || DialectLevel < 2002`) is two members.

### 2.5 Bind/emit phase separation (the "no codegen on errors" fix)
`CompilerDriver` runs `bind → conformance-pass → (halt if errors) → emit`. **Binding** (producing the `BoundProgram`)
and **emission** (rendering C# from a valid `BoundProgram`) are distinct phases and the driver gates between them.
Emission is never reached when parse, bind, or the conformance pass produced an error.

**Verdict surfaces include the pass.** `CheckOnly` / `check-batch` = stop after bind **+ the conformance pass** — the
pass is part of the verdict; only emit is skipped. `CheckOnly`, `check-batch` and `EditionHarness`
include pass diagnostics in their verdicts (the strict edition band
codes come from the pass, so a bind-only verdict would silently drop every edition diagnostic).

## 3. What is NOT an introduction gate

- The **§2023:8.9 reserved-word funnel**: rejects a *genuine user-word* spelling at/above the edition where the word became
  reserved (`COBOL0901`). The inverse gate (word→reserved); it lives inside the
  `VersionConformancePass` (the parse-tree arm's `CobolWordGate.CheckCobolWord`).
- The **operand-loop boundary guard** (`keywordContinuesHere()`, on the VALUE clause's operands among others): it ends a list where a
  keyword continues the entry, not an edition gate.
- The **vendor JSON/XML `COBOL0313` disposition**: a dialect/vendor-extension disposition, not an ISO edition gate. It
  lives in `ParseErrorDiagnoses` as a **token-keyed vendor hint** — a parse-error re-diagnosis of
  hard-reserved tokens, not an ISO edition gate. No signature table stands behind it.

## 6. Risks

- **ANTLR optional-block / DFA greediness** on the two OPEN name-list sites (SHARING, RETRY) and the shared comparison
  DFA (boolean ENTRY): the one place static reasoning cannot fully certify. Contained by the adversarial characterization
  fixtures for the OPEN name-list collision (`OPEN INPUT RETRY FOREVER.` with files so named stays a two-file-name list).
- **Parse-arm ↔ bound-arm assignment** must be correct for every version-gated construct: an introduction/removal or
  otherwise purely-syntactic gate belongs on the parse-tree arm (so it fires on recognition even when the construct
  also fails to bind), and only a genuinely-semantic gate (identity = a resolved bound attribute) belongs on the
  bound-tree arm. No `.Syntax`/parse back-reference is added to a bound node to bridge the two (the BoundTree
  invariant); a misassigned syntactic gate would silently drop its diagnostic on a semantic-error path.
  Every BOUND-arm construct names the resolved fact that keeps it
  there, and no construct is gated from both arms. The edition diagnostic of every gated construct's own
  `constructs/` program outlives the bind when its procedure-division operands are broken.
