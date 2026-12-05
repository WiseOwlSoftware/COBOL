## Entry 4387 — 2026-12-04 22:03 PST — A failed CALL, a START NOT EQUAL and an uncovered I-O status cite the rule of their edition (PB6760, PB6712)

PB6712's first half taught the run-time "program not found" message to take its citation from the CALL site
(`notFoundRule`), because the activation boundary has no edition of its own. The same boundary raises two more failures,
and train 20261204T204902Z-b1 saw both still name the 2023 clause at `--std 85` (PB6760). The re-probe on this tree:
a contained program that CALLs its active container printed `(ISO §2023:14.9.4.4 GR3f — EC-PROGRAM-RECURSIVE-CALL)` at 85.

**One argument per rule became one struct.** `ProgramTable.CallProgram` now takes `notFoundRule`, `resourcesRule` and
`recursiveCallRule`, and the boundary reads them through `CallSiteRules`, whose defaults are COBOL-2023's text, so a host
or a pointer CALL that passes none still prints 2023's. `CallEmitter.SiteRulesText` chooses each with `EditionInfo.CiteRule`
and passes only the ones that differ from 2023: §1985:X.5.2.4 GR3 (not available, which covers both not found and
resources) and §1985:X.5.2.4 GR15 ("a called program must not execute a CALL statement that directly or indirectly calls the
calling program") at 85; §2002:14.8.4.3 GR3c / GR3e and §2014:14.9.4.3 GR3c / GR3e at 2002 and 2014. The code-load arm of
`ProgramTable.Create` takes the site's not-found rule too. The `char_call.85` snapshot changed by exactly the two new arguments.
A runtime-side edition switch was considered and refused: the analyzer (WOCA0001) refuses a string chosen by edition outside
`EditionInfo.Cite`, and the landed half had already put the choice in the emitter.

**The START NOT EQUAL refusal** (the addendum of 2026-12-03) cited §2023:14.9.41.3 SR3 at 85. COBOL-85 states the
exclusion as the KEY phrase's general format, whose operator list has no NOT EQUAL, so COBOL0862 now cites §1985:VIII.4.7.2
or §1985:IX.4.7.2 by the file's organization, and §2002:14.8.37.2 SR3 / §2014:14.9.37.2 SR3 at those editions. Golden
`pb6712-start-not-equal` (refused at every edition) and the `EditionCitationNetDriftTests` pin.

**A fifth site, found while sweeping the ratchet's I/O files:** an OPEN of a missing file with no FILE STATUS clause at 85
ended with `(§2023:9.1.13.1)`. `CobolFile.TerminateOnUncoveredFatalStatus` now asks the connector, which cites its module's
I-O status paragraph through `ExceptionState.EditionRule` (§1985:VII.1.3.5 p3, §1985:VIII.1.3.4 p3, §1985:IX.1.3.4 p3: "the
implementor determines what action is taken").

**The ratchet counted lines that were already right.** `RuntimeMessageEditionRatchetDriftTests` counted every line with a
§2023 literal, including `EditionRule("§1989:…", "§2023:…")` calls. It now skips a line that chooses by edition, and the
re-measure is 280 lines in 64 files (was 297 in 66). PB6712 stays `half`: those 280 lines still need reading one by one,
and many are reachable only under exception checking, which COBOL-85 cannot turn on.

Self-review: one mechanism for the CALL rules (the call site picks, the boundary reads); no runtime edition table; the
2023 defaults live once, in `CallSiteRules`, and the emitter leaves out any rule equal to 2023's. RunTimeMessageEditionCitationTests
checks the defaults at 2023. Targeted tests on the final tree: Conformance 282/282 (RunTimeMessageEditionCitationTests, EditionCitationNet,
ActivationResources, RecordDelimiterClause, the START and CALL goldens), RepoDrift 283/283, Unit drift 202/202, Characterization snapshots 14/14.

