## PB6253: one whole-group parse pass, run only by the reservation gate loop

**The mechanism.** Every round of the §2023:8.9 gate loop (`ReservationGateRewriter.ParseToFixpoint`) parses the whole
stream once and frees a gated word from the round's declarations and from its syntax errors' offending tokens. Which tokens
a round reports is its error recovery's. The pass was written per caller: `Frontend.ParsePass` (SLL under
`BailErrorStrategy`, then LL under `CobolErrorStrategy`) for the group's parse and its copies, and an inline lambda in
`FragmentParse.ParseUnit` (one LL pass under ANTLR's `DefaultErrorStrategy`) for a parameterized skeleton re-parsed from
the external repository. So the same text could be read two ways, and every change to the pass (PB396's speculative SLL
rule, the listener order) had to be made twice. `Frontend.ParseCopyOf` also rebuilt the first offender with
`FirstOffender` and `Tee`, though the gate's `OffenderWitness` already held the offenders.

**Re-probe.** At base 9ee2c7f381 the two copies were as the note describes (`Frontend.cs` ParsePass/ParseCopyOf/FirstOffender/Tee,
`FragmentParse.cs` ParseUnit). The repository's sweep for `.compilationUnit()` found those three call sites and no other.

**The fix.** `CobolTokenStream.ParsePass` is the one pass (seek, reset, the SLL-then-LL pair, the reading's listener and the
gate's witness on the authoritative pass only). `ParseToFixpoint` calls it itself and takes the caller's per-round listener
factory (null for a reading that only asks whether the text parses), so no caller can hand the loop another pass. It returns
`GatedParse(Tree, Offenders)`, the last round's tree and offending tokens. `Frontend.ParsePass`, `FirstOffender` and `Tee`
are deleted; `ParseCopyOf` reads its first offender from the result; `ParseUnit` recovers under `CobolErrorStrategy` and
reads its verdict from `NumberOfSyntaxErrors`. DESIGN-architecture-review §8.4 and DESIGN-frontend-grammar (the
token-level reservation gate) name the pass.

**Tests.** `ReservationGateParseEntryDriftTests` is rewritten: `compilationUnit()` is called only in `CobolTokenStream.cs`,
and the pass only by the loop. `GroupParseAgreementDriftTests` (new) parses three free-form groups at 2002 (a freed data-name,
index-name and paragraph-name) through the front end and through `ParseUnit` and asserts equal tree shapes and TokenRetypes.
A mutation that put `ParseUnit` back on the default strategy left the agreement cases green. The structural test is the
guard, and the agreement test pins the boundary.

**Neutrality.** `compare_oracle.py`: `=== ARCH-ORACLE: IDENTICAL — 23833 cases (baseline 9ee2c7f38153, new 635317ceebe9-dirty) ===`;
`compare_oracle.py --parse`: `=== PARSE-ORACLE: IDENTICAL — 23833 cases (baseline 9ee2c7f38153, new 635317ceebe9-dirty) ===`.

**Self-review.** Architecture: one pass, one caller, and the pass lives beside `Parser`/`Prepare`, the place every reading
gets its parser. Code: the old `FirstOffender` kept a null offending symbol where `Offenders` skips it, and the first
non-null token is the same either way. Performance: each round builds its listener before the SLL try, one small object per
round where the old code built it only on the LL fallback. Duplication: none left (sweep above).

**Targeted tests.** Unit filter (gate, token stream, edition reads, words, repository, parameterized, debugging lines,
embedded blocks): `Passed! - Failed: 0, Passed: 327`. Conformance filter (parse oracle, parameterized, repository,
debugging lines, embedded): `Passed! - Failed: 0, Passed: 102`. `work.py check`: 5442 items well-formed. `semgrep/verify.py`: PASS.
