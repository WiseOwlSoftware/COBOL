## Entry 4443 — 2026-12-05 22:04 PST — PB6811: the area-A rule moves onto the token stream and the list-end rule onto its loops, so cobolWord carries no predicate and the cold parse costs 44% less CPU; The gate's fixed overhead: test hosts on the built dll and a build without the Benchmarks project (PB6824); Binder hot paths: the declined-construct ancestor walk and the recursive data-forest iterator (PB6819, PB6820); Every speculative reading predicts through one warm DFA, and the procedure references are gathered once per token stream; CodeWriter stops re-parsing its own output with Roslyn (PB6822); The debugging-line check parses only the units that hold a debugging line, and PB6812 is measured

### PB6811: the area-A rule moves onto the token stream and the list-end rule onto its loops, so cobolWord carries no predicate and the cold parse costs 44% less CPU

The first slice measured the bound (removing every `cobolWord` predicate cut the cold parse CPU a third) and recorded the design. This slice builds it.

**Mechanism.** ANTLR's LL(1) analysis gives up on a decision as soon as an alternative's left edge reaches a predicate, and every decision whose alternatives can begin with a name reaches `cobolWord`, which carried `{!nextEntryOpensHere()}?` on all 68 alternatives and `{!keywordContinuesHere()}?` on 67 of them.
- The area-A rule (PB6011, PB6018) is now a fact of the token stream. `MissingPeriodStream.InsertInto`, run by `FrontendDriver.NewParser` over the filled stream, puts one virtual separator period (a `DOT` with an empty span at the opener's line and column) before an area-A opener whose previous program-text token is no period. Two arms, told from the tokens: an INTEGERLIT in the data division, and a procedure-name token in a sentence of the procedure division that a period or SECTION follows. The division is read off the header words (a four-state machine). `CobolErrorListener` hears no error AT a virtual period; `MissingPeriodStream.Violations` reports each one once as COBOL0307 "missing token before" the opening through `ParseErrorDiagnoses.BuildMessage`, and `MissingPeriods` counts into `NumberOfSyntaxErrors`. A foreign run the virtual period ends (`01 W-X PIC X FOO` then `05 W-Y` in area A) is refused by name before it (COBOL1941 for FOO), through `ClosedFormats.RefusalOf`, the one refusal `ClosedFormatPass` now makes too: the unit's missing period keeps it from that pass (PB4301). The stream pass walks the default channel through `TokenSpan` (PB6241). Editions without areas (2002 on, free form) get an empty opener set and no insertion.
- `{!keywordContinuesHere()}?` is at the left edge of the body of the 21 loops (17 rules) that can take a name and end at a keyword. It answers false at once unless the lookahead is one of the words `cobolWord` offers as names (`ParserGrammarFacts.IsKeywordNameToken`). `OperandListKeywordDriftTests` derives the loops from the ATN and fails for a loop that can take a name and end at a keyword yet lacks it.
- `gen-cobol-words.ps1` generates `cobolWord` without predicates.

**What the oracle showed.** `scripts/arch/compare_oracle.py --base c244fa45f2 --diff`, 24,279 cases: the first run differed in 45 diagnostics and 22 trees; the causes were two.
- ANTLR's deserializer inlines a rule that is one set of tokens (`ATNDeserializer.InlineSetRules`). Predicate-free `cobolWord` became a 68-token `SetTransition` at 191 call sites, and the ATN-derived facts that ask which tokens a rule spells read it as keywords: END-METHOD became a scope terminator of 30 statements, so `DISPLAY END-RECEIVE.` stopped being refused as COBOL0901 (the statement "could end" before the word). `ParserGrammarFacts.IsNameSlot` (a set that holds IDENTIFIER) is now excluded from `ScopeTerminators` and from `ReservationGateRewriter.RuleSpells`.
- `ParserGrammarFacts.UnguardedFirst` entered `cobolWord`, so the literal family hints ("or a literal") listed NULL and the literal kinds one by one. It no longer enters the name rules.
After those, and the review's round 1: 9 diagnostics cases differ (all expected) and 13 trees.
- The 7 PB6011/PB6018 negatives at 1985: the COBOL0307 sentence for a missing period before an area-A opener said "cannot parse construct near 'X'" (a failed predicate) and now says "missing token before 'X'", the wording pb5924 and pb3390 always had. Their goldens follow. pb3390 at 1985 keeps its COBOL1941 report of FOO (review R1-1).
- pb4207 (85, 2023): `DISPLAY W-Z UPON.` reads "unexpected '.'" as before: the name after UPON is now a plain set match, and its mismatch is refused unrepaired (`CobolErrorStrategy.RecoverInline`), never a conjured name.
- Trees: 12 are the virtual period replacing the conjured `!DOT@-1`; two (g2-value-sr15-decimal) show one more conjured `!RPAREN@-1` in an already refused program with identical diagnostics.
pb5924 x2, pb3390 and 1985-SR-XI_3_1_1 report exactly what they did, and the other 1,985-edition negatives are unchanged.

**Measure** (cold `FrontendDriver.Parse`, CPU, 10 runs each, median, this machine loaded the same for both): g85_f34_03.cob 1062 ms to 602 ms (-43%); NC101A.cob 1196 ms to 672 ms (-44%); the experiment's bound was -33%. Generated parser predicated decisions (`LL1Analyzer.GetDecisionLookahead` reaching a predicate): 895 of 1,272 to 700 of 1,270, pinned by `PredicatedDecisionDriftTests`.

**Tests.** `AreaAOpeningDriftTests` (no grammar rule asks the area; the stream pass reaches every operand token), `OperandListKeywordDriftTests`, `UserWordSlotDriftTests`, `EditionReadDriftTests` (the 21 loop sites replace the 67 alternatives), `PredicatedDecisionDriftTests`: 59 passed. The conformance refusals of the touched cases: 260 passed. `generate.py --check` GREEN.

**Finisher (train perf1 RED).** Three reds were this branch's, each red on the branch alone at its merge of main. (1) The predicate-free `cobolWord` became one set match whose mismatch ANTLR repairs by single-token insertion, so `DISPLAY W-Y UPON.` said "missing token before '.'" where main says "unexpected '.'" (`ReservedWordPositionConformanceTests`, 5 cases): `CobolErrorStrategy.RecoverInline` now refuses a `cobolWord` mismatch unrepaired, and the diagnostics are main's again. (2) The decisions that read a `cobolWord` first became LL(1) switches, each with ANTLR's own `default: throw NoViableAltException` arm: the generated parser's pin in `ThrowArmRatchetDriftTests` rises 150 to 161, with the reason beside it. (3) `FrontendDriver.LexAndParseOnce` read `parser.EditionInForce` for `MissingPeriodStream.Violations`, a new edition read (`EditionReadDriftTests`): it passes the edition the driver already decided and handed the parser.

### The gate's fixed overhead: test hosts on the built dll and a build without the Benchmarks project (PB6824)

Measured first, on an unchanged Debug tree. Solution build with the compiler server off: 121 to 131 s; a per-gate private server: 115 s cold (8 %), so it was not adopted (a 1 GB server left behind the build, its lifetime unbounded on Linux). Conformance `--list-tests`: 62 and 69 s by project, 44 and 54 s by built dll. A filtered 13-case RepoDrift run: 5.7 s by project, 3.3 s by dll.

Fix: `Host.test_dll` gives each assembly's built dll, and the listing (`list_population(built=...)`) and every test host (`Host.run_host`) start on it, so no MSBuild evaluation of the project runs at the up to three starts of an assembly. `Host.build` builds `WiseOwl.Cobol.Gate.slnf`, the solution less the Benchmarks project (10 s, read by no gated target). Every verdict and record is unchanged. Drift case `case_03` in `scripts/selftests/gate/test_host.py` pins the command shapes, the filter against the solution and `HOST_STARTS_PER_ASSEMBLY = 3`. All 12 gate self-tests GREEN; a real Conformance preflight host on the dll passed its 5 cases.

Not done, filed as a lead under kb/Work/PB6824/: Conformance discovery (45 to 65 s a start, three starts) and the folded preflight. The two PB6808 csproj leads were not touched: PB6808 is not on main. The full gate was not run, held by the coordinator until PB6807 lands.

### Binder hot paths: the declined-construct ancestor walk and the recursive data-forest iterator (PB6819, PB6820)

PB6819: the section 8.9 funnel (`ParseArm.VisitCobolWord`) walked from every word to the tree root asking whether the word sat inside a declined VALIDATE construct. The walk now asks `DeclinedFacilityPass.IsDeclined` once of each node it would enter: the parse arm's `VisitChildren` skips every node of `DeclinedConstructRoots` (a validation clause whose stage is built excepted), so no word inside a declined construct reaches the funnel and the per-word ancestor walk is gone. Being keyed by the set, a new declined grammar rule is skipped with no edit; `DeclinedFacilityDriftTests.ParseArm_SkipsEveryDeclinedRoot` derives its check from the set. `EnclosingDeclinedConstruct` stays for `FormatWordDriftTests`.

PB6820: `DataBinder.DeclaredForest` was a recursive `yield` iterator re-run by about 21 passes per unit, and `ConformanceForest` filtered it with `TypeAnchor`, an ancestor walk per item. Both are now one explicit-stack iterator (`WalkForest`) that carries the TYPE anchor down. The forest is deliberately not cached, because ExpandTypes and other passes change its shape between reads. The PB4302 siblings `IndexDeclaration.Under`, `RecordPlans.Descendants`, `CheckGroupValueDeclarationsPass.Subordinates`, `CheckSignClausesPass.SignedSubordinatesTheClauseReaches` and `OoDataBinder.Flatten` use `DataItem`'s explicit-stack walks. `RecursiveIteratorDriftTests` makes the shape a test failure under Binding/ (it allows six walks, with reasons in the test: `BinderDriver.Containees` over the unit tree, left to PB6816; two bound-statement walks; a parse-tree operand walk; a RENAMES-leaf walk; and `Place.Walk`, the REDEFINES view walk of one record, which is bounded by the record's group depth and asked once per view place).

Measured: 5 runs of `check-batch` on 40 copies of IX113A and of NC101A, before and after, show no difference beyond the roughly 10 percent run-to-run spread, so no saving is claimed. Behavior check: a temporary comparison of old and new forests, sequence for sequence, over 459 NIST programs and 3,000 conformance cases found no mismatch, and PASS/FAIL counts were identical. Unit tests over the binder, OO, declined-facility and format-word areas: 3554 passed, 0 failed. The full gate was not run: the coordinator held it until PB6807 is on main.

### Every speculative reading predicts through one warm DFA, and the procedure references are gathered once per token stream

kb/Work PB6813 (cluster PB6808). `CobolParserCoreBase.Reading` built a `ParserInterpreter` per call, and the Antlr4 constructor gives each one an empty private `DFA[1272]` and prediction-context cache, so every reading re-simulated each of its decisions over the 8,058-state ATN. A temporary stopwatch around `Reading` showed 400 readings (a program of 400 paragraphs with a `GOBACK` inside an `IF`, plus one bare `GOBACK.` sentence that asks the question) took 3.0 s of a 5.0 s `check-batch` compile of that one file. `ProcedureReferencesToTheWord` then rescanned the whole token stream on every parse pass, because `Reset` dropped its memo.

Fix: a nested `ReadingInterpreter` replaces the simulator with one over a process-wide `ProbeDfa` (the DFA array and context cache, created once from the grammar's ATN). ANTLR publishes DFA states and edges under per-DFA locks, the way the generated parser shares its static DFA between parsers, so parallel compiles and the warm worker share it safely. It is kept apart from the generated parser's DFA so the authoritative parse sees exactly the state it saw before. The references memo now survives `Reset`; each pass checks once that the stream is the same object with every token's type and channel unchanged (a gate round that frees a word invalidates it).

Measured on the Debug `cobol.exe` (`check-batch`, process CPU, best of two): the 400-paragraph program 5.0 s to 3.1 s; it plus a variant with 50 bare `DISPLAY.` sentences, 14.3 s to 6.6 s; the variant alone 7.2 s to 3.5 s; a 40-line program 0.9 s both. Differential of the old and new `cobol.exe` over 172 conformance-suite and scratch programs (110 random, 60 diagnostic-named, 2 witnesses, edition from the path): exit code, stdout, stderr and the SHA-256 of the emitted assembly identical for all 172 (47 compiled, 125 refused with diagnostics).

Tests (`BareVerbSentenceEvidenceTests`): the references are gathered once per token stream and not once per pass; a retyped token makes the next pass rescan; two readings share the DFA (the second adds no state). `ParserGrammarFactsDriftTests` green. Self-review: one rule in one place (the shared DFA has one holder); no allocation on a hot path beyond the per-pass shape snapshot (one `long[]` per pass, only when the question is asked); no wall-clock test.

### CodeWriter stops re-parsing its own output with Roslyn (PB6822)

CodeWriter wrote each statement's C# and then asked Roslyn's parser where the statement's first sequence point lies
(`ParsedPoint`: one `SyntaxFactory.ParseStatement` per line that the old `SimpleStatement` fast path did not take), and, at the end of
each statement that began with a constant local (`bool __sizeErrN = false;`, every 1985 arithmetic statement), parsed the statement's
whole text again (`Kept`). A gate-free measurement of the build at origin/main (`WO_T`-style counters in a scratch build, EmitBound
only): the 40-line program g85_f34_03 made 37 `ParsedPoint` calls (86 ms, 84 ms) and 3 `Kept` calls (28 ms, 23 ms) of a 275-312 ms
EmitCSharp phase; IX113A made 2714 and 265 (about 230 ms and 60 ms) of 590-674 ms.

Fix: the emitters write from a closed set of shapes, so `LexicalLine.TryRead` reads a line's point by the keyword it begins with,
the closing parenthesis of an if, while, switch, lock, using or for header, the first semicolon outside a string or character literal, a
declaration's name and whether its initializer is a literal (the droppable locals). It answers only a line whose shape it knows with
certainty and refuses the rest to the parser (lambda or switch arm before the point's end, interpolated, verbatim or raw string,
comment before the point's end, generic, array, nullable or pointer type, several declarators, a label, a continuation such as
`else if` or `} catch`, any other keyword). `LexicalLine.MayBeRead` settles a constant local that no line reads (the 1985 size-error
flag, only ever assigned) without a parse; any other mention of the name goes to the parser. `SimpleStatement` is deleted: its shapes
are a subset of the lexical reading. The remaining parses are the PERFORM n TIMES count local (read in the loop condition, so
the parser decides) and unusual shapes.

Proof: output is byte-identical (a differential of the emitted C# of two builds over 213 + 463 sampled conformance cases and NIST
programs, 120 + 227 of which reach C#: 0 differ), `CodeWriterTests` holds `LexicalLine` equal to the parser on 52 hand-written shapes, refuses 27 others,
refuses or equals it on the review's 318 adversarial lines and 18 statement probes (`Listing/Fixtures/LexicalLines.txt`, `LexicalKept.txt`), and equals
it on every lexically read line of 21 NIST programs' generated source, programs of every module. Review R1-1 found four shapes the first reading
answered otherwise (`default (long)` with a space, the range `1..2`, `T[ ] x`, and `p->f` read as an assignment of a local `f`): a number is now read
as C#'s lexer takes its token, `default (T)` as a default expression, `[ ]` as an array rank, and a name counts as assigned only where a statement,
an argument or a declared variable begins. Over the 112247 distinct lines of the differential's C# the reading answers 30878 (30873 before) and
differs from the parser on none.

Overlap: PB6821 (pb6821-perf) edits `CodeWriter.cs` (a `DeferBlock` added beside `Block`, one line in `Line`); this change edits
`PointOf`, `Kept` and deletes `SimpleStatement`, so the two merge cleanly except for neighbouring hunks.

After: EmitBound on the 40-line program 165-190 ms (was 275-312); on IX113A 320-385 ms (was 590-674), with `ParsedPoint` at 0 calls
and `Kept` at 128 (the PERFORM TIMES count local), whose parse now carries the first-use JIT of the parser that Roslyn's own
`ParseText` pays anyway. Whole-process CPU of `cobol.exe` (7 runs, host at full load) is within noise on the 40-line program (median
4109 ms before, 4141 after) and 12.5 s before, 11.8 s after on IX113A. Verdicts: `CodeWriterTests` 124 passed; Listing, SequencePoint,
Pdb and Snapshot unit tests 1170 passed; `gate.py --audits-only` GREEN.

### The debugging-line check parses only the units that hold a debugging line, and PB6812 is measured

PB6814 (§1985:VI.7.3, "with or without" the debugging lines): `ReportDebuggingLinesBreakingTheProgram` and `...AsSource` re-parsed the whole compilation group in each direction. A source unit without a debugging line reads the same in both directions, so `DebuggingLineUnits.Slice` now gives each direction's parse only the tokens of the top-level units that hold one of its lines, plus the EOF. It answers the whole stream where a slice could drop something: a line between units, units that share a source line, one unit, or every unit. The as-source stream is lexed again from other text, so units are sliced by their source lines taken from the main parse's tree.

Measured first (Debug, serial check-batch): the copies cost 10 to 12 percent of the main parse, not the +100 to 200 percent the note estimated. A generated 40-unit program with one debugging unit: wall time of 12 check-batch runs 7.2 s and 7.6 s before, 6.5 s and 6.6 s after. Diagnostics are byte-identical over 14 multi-unit programs at 85 (COBOL7061 raised in both directions among them), before and after from one binary with the slice switched off. Targeted tests: `DebuggingLineUnitsDriftTests` (5 cases, pins the unit set and each fall-back arm) with the group-parse, gate-entry and token-stream drift tests (10 passed), and the 74 conformance cases whose names carry "ebug" (74 passed).

PB6812: counters in `ParsePass` and `ParseToFixpoint` showed 0 SLL fallbacks on valid source over 703 passes, 1.00 parses per program, and 1 gate fixpoint in about 1,100 with a second round. The discarded SLL pass is 2 percent of a small negative program's parse and about half of a late-error 3,200-line program's. LL-only is 20 percent slower overall, so "a round after LL goes straight to LL" was not made. The cost that scales with an error program is PB6813's per-error `Reading` (8.5 s for 14 errors in a 25-paragraph program, found by stack sampling). PB6812 stays open for the late-error residual; the table is `kb/Work/PB6812/2026-12-05-measured-sll-ll.md`.

