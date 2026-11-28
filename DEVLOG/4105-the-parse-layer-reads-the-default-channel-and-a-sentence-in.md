## Entry 4105 — 2026-11-28 12:44 PST — The parse layer reads the default channel and a sentence in one place, its screens report one typed shape, and CA1508 is off

Wave 20262184 group H, four R2 findings of the PB1754 review on the parse layer and the analyzer configuration.

**PB6318 (CA1508).** At `AnalysisLevel=latest-all` the Compiler project and its references carried CA1508 at 80 sites, the six
CallBinder hits the note names among them; the R2 review triaged every one a false positive of the `if (x is not { } v)
return ...; local = v;` guard idiom, whose code fix deletes live CALL, GOBACK RETURNING, SET ADDRESS and ALLOCATE logic. The
solution's analyzer configuration, `WiseOwl.Cobol.globalconfig`, imported by `Directory.Build.props`, sets the rule to none
with that reason; the same build then reports 0 CA1508. MatchWhen's PB2738 `SuppressMessage` is deleted.

**PB6250 (boolExprAhead).** The scan for a boolean operator of the current condition ended at a 41-verb hand list. A new drift
test run against that list named 18 statement openers it crossed (ALTER, ENTER, GENERATE, INITIATE, SUPPRESS, TERMINATE,
COMMIT, ENTRY, USE, UNLOCK, RECEIVE, ROLLBACK, DISABLE, ENABLE, PURGE, SEND, VALIDATE, EMBEDDED_BLOCK). The list is deleted and
the scan ends at `StatementOpeners(Atn)`, the set the same class already reads off the ATN. A second test pins that no token a
condition is written with is an opener.

**PB6241 (sentence extent).** Nine hand walks of the default channel and of a sentence's extent in CobolParserCoreBase,
EmbeddedBlockReading and ConditionalPhrases, and four sibling walkers in CobolErrorStrategy, become one reader, `TokenSpan`
(`NextDefault`, `PreviousDefault`, `EndsSentence`, `SentenceStart`, `Sentence`). The one behavior difference:
ProcedureReferencesToTheWord's backward scan stopped at a period on any channel, and now stops at a default-channel period,
the sentence the parse reads. EmbeddedBlockReading asks the grammar's period that is also a separator in the text, since
before the block is read the period of `T.A` is a DOT token of the block.

**PB6254 (screen reporting).** The token screens flattened their descriptor into a `[COBOLxxxx]` message prefix and forged
`SyntaxError` calls with a null recognizer, through four reporting shapes, sharing the parse's cascade cap: a probe of 22
`DISPLAY W-X;DISPLAY W-X` sentences reported 20 COBOL2631 on main. Every screen now yields `ScreenViolation` and the listener
reports it through `CobolErrorListener.Report(ScreenViolation)`; `SyntaxError` alone parses the strategy's prefix and keeps the
cap. The same probe reports 22. The COBOL2419, COBOL5818 and COBOL5842 frontend twins are deleted.

**Neutrality.** `python scripts/arch/compare_oracle.py --base ee7b1070c3` on the reviewed head (the working tree
differing only in this entry's design-doc paragraph): `=== ARCH-ORACLE: IDENTICAL — 23763 cases (baseline ee7b1070c32c,
new e4fb07aa9626-dirty) ===`. The two known differences (screens uncapped, the default-channel sentence end) reach no
captured case; the unit tests pin them. DESIGN-frontend-grammar §SR7 now describes the one screen shape and its uncapped
reporting.

Tests: BoolExprAheadBoundaryDriftTests, TokenSpanDriftTests, ScreenReportingDriftTests. No inventory row moves (each note is a
behavior-neutral restructuring, `closes_rows: []`). No diagnostic code allocated.

