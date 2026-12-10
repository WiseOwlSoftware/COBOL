## An undefined-name diagnostic prints the word as written at 2002 (PB6176, part)

Re-probe: `--std 2002`, `01 A<U+10A0>B` and `DISPLAY Z<U+10A0>B` gave COBOL1639 with the written word in the first quote and the private-use stand-in (`CobolNames.EditionSpelling`'s `Reserved` character) in "gives the name '...'".

Fix: `NameResolution.ReportUnidentified` prints the head and qualifiers from their tokens (`WrittenSource.Of`), and `DataBinder.Spelled` reads each child through `CobolWordRule.WrittenText`. The comparison keys are untouched. Test: `UndefinedNameWrittenTextTests` (2002, 2014, 2023), 3 passed. The design text in `DESIGN-frontend-grammar.md` names what still shows the stand-in: a data-division clause operand (`WrittenDataName`), the listing's data map and cross-reference. PB6176 stays open for those.

This wave also replays the nine commits of w20262435b (PB6599, PB6632, PB6584, PB6585, PB6399, PB6715, PB6965, PB5642, PB5760) onto main; two conflicts (`IntrinsicBinder`, `IntrinsicCitations`) were resolved by keeping main's `BoundFailure.Refused` and the branch's per-edition citations. Not started: PB5578, PB6038, PB6070 and the PB5922/PB6118/PB6488 citation sweep.
