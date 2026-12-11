# PB6745: the six undecided 1985 code reads, decided from the text (2026-12-10)

Each record below was `undecided` (its reader said CONFORMS, its refuter said DOUBTFUL or OVERTURNED). Each was decided
from the 1985 text, with the deciding probe re-run at `--std 85` on this tree (67c74d628c), by an adjudicator who did not
read the other adjudicators' work, and `cite.py --check` printed OK for every citation. Probe sources and runs:
`E:/COBOL-coord/scratch/finish-1985-reads/probe-A1..A3*`.

**1985-GR-VII.1.3.5-3 CONFORMS.** A 3x status on an open sequential file is latched, replayed with its USE procedure by
every later verb and ended by CLOSE; a failed OPEN leaves the file closed, so the next READ answers 47 and a re-OPEN
re-attempts. §1985:VII.1.3.5 GR3 leaves "an implementor-defined technique" to the implementor; `docs/conformance/7/DOC-A.1-105.md`
documents ours (the closed state is the corrected state). A documented technique the text allows is CONFORMS.

**1985-GR-VII.2.8.4-3 CONFORMS.** The refuter's finding (OPEN ... REVERSED refused with COBOL2210 on a file whose RECORD DELIMITER
is LINE-SEQUENTIAL) was kb/Work PB6965, landed: the phrase is accepted and ignored (§1985:VII.4.3.4 GR10), probed at this tree.

**1985-GR-VII.3.8.4-3 CONFORMS.** The refuter's finding (a REWRITE through a record description shorter than integer-1 refused
with 44) was kb/Work PB6966, landed (`docs/conformance/3/D-FIXED-REWRITE-SIZE.md`, `DialectBehavior.FixedFileRewriteCountsFileRecordSize`):
at `--std 85` the REWRITE length is the file's integer-1 (§1985:II.2.1.4.1: "All input-output operations on the file can process only this one record size"), probed 00 at this tree.

**1985-GR-VII.4.7.4-9 CONFORMS.** The refuter read GR18 literally (only a WRITE with the END-OF-PAGE phrase raises the condition).
That reading makes both imperative statements run on overflow, the result Amendment 2's GR9 removed; §1985:VII.3.7.4 GR1 ties the
condition to FOOTING, not to the phrases written. Probed: a NOT-only WRITE runs NOT END-OF-PAGE only when no end-of-page condition occurs.

**1985-SR-XII.2.3-9 and 1985-SR-XII.3.3-7 CONFORMS (one scanner, one determination).** The compiler refuses a pseudo-text-1 that is
only a comma or semicolon, `==,==` included, because `docs/conformance/3/D-TW1.md` makes a comma, semicolon or period written
immediately before a closing pseudo-text delimiter a separator (the separator space's optionality, §1985:IV.4.2.1 SR8). The XII.2.3
adjudicator read §1985:IV.4.2.1 SR1 and SR2 the other way: the space that follows a comma is part of the comma separator, so a comma
followed by `==` is no separator and `==,==` holds one text word that SR9 does not reach. The text allows both readings. The
determination stands and both rows close on it, as the batch-5 rulings close on a documented determination; the XII.3.3 adjudicator
confirmed the SR7 half (`==, ;==` refused, a comma and semicolon around a real word accepted). Reversing D-TW1 would also change how
`==STOP RUN.==` matches, so that is a decision for its own note, not a ride-along: lead for the operator, `TextWordScanner.SeparatorFollows`
(`src/WiseOwl.Cobol.Frontend/Preprocessor/TextWord.cs`) is the one member.
