## Adjudicate 1985 failed-OPEN re-OPEN (PB6967) and NOT END-OF-PAGE in the footing area (PB6968)

Both rows were left undecided by the 1985 code re-read (reader CONFORMS, refuter DOUBTFUL). Re-probed at `--std 85` on this
build; neither diverges, so no runtime change.

**PB6967 (1985-GR-VII.1.3.5-3).** OPEN INPUT of a missing file 35, CLOSE 42, file made through a second FD, OPEN 00, READ 00.
§1985:VII.1.3.5 GR3 leaves the correcting technique implementor-defined (item 44 of the implementor-defined list);
DOC-A.1-105 defines it as CLOSE, and for a failed OPEN the closed state. A CLOSE of the unopened file answers 42, so no
program verb could invoke a technique otherwise and no program could retry an OPEN after a 35. Verdict CONFORMS.

**PB6968 (1985-GR-VII.4.7.4-9).** LINAGE 6 FOOTING 3, WRITE with only NOT END-OF-PAGE: transfers at counter 2 and after the
overflow (7), not at counters 3 to 6 nor on the overflow write. The literal reading of GR18 ("with the END-OF-PAGE phrase") is
rejected: it would take opposite arms for the footing area and for the page overflow, two causes of one condition
(§1985:VII.3.7.4 GR1). Recorded in `docs/conformance/4/NOT-EOP-FOOTING-1985.md`. Verdict CONFORMS.

Both verdicts, each with its written refutation reasoning, are in `kb/Work/PB6967/2026-12-10-adjudication.md` and
`kb/Work/PB6968/2026-12-10-adjudication.md`, recorded with `code_reads.py adjudicate`; both notes are landed and name their
row in `closes_rows`.
