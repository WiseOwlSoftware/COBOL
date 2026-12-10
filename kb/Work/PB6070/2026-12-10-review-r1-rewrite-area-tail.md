# PB6070 review round 1 (2026-12-10): the REWRITE of a record read wider than its description

**Finding R1-1 (medium).** With the READ bound widened to integer-3, a line sequential READ delivers a 100-column line whole
(FS=00, DR=100) over an 80-position description, but the REWRITE of that record at DR=100 wrote spaces over columns 81-100:
the image the compiler sends is the program's 80-position record area, and the runtime space-filled it to the DEPENDING
length (`RecordFill.Fit`). Reviewer probe `E:/COBOL-coord/scratch/review-train-20261210T143213Z/rw.cob`.

**Root cause, wider than the finding.** The record area of a file whose Format 2 integer-3 exceeds every description is
integer-3 wide (§2023:13.18.43.4 GR2), but no record description, and so no storage of the program, covers its positions
past the widest description. The connector already held them, as the tail of `RecordArea.CurrentRecord`, and no REWRITE
read them back. The same defect predates PB6070 in the record sequential and the relative REWRITE (and the indexed one,
the same call), whose READs always delivered the stored record whole: control on main's build,
`pb6070_rewrite_record_relative_past_description` gave `[X|A | ]` (columns 111-120 lost) for both files.

**Fix.** `RecordArea.WithAreaTail`: a REWRITE whose length reaches past the sent image takes the positions past the
area's width from the current record before any space fill. Called by `SequentialConnector.RewriteRecord` (line and
record sequential), `RelativeConnector.Rewrite` and `IndexedConnector.Rewrite`.

**Goldens** (`conformance-suite/cases/14.9.35-REWRITE/`, accept 2023): `pb6070_rewrite_line_sequential_past_description`
(the tail kept at DR=100; GR17 b) '44' at DR=110 with the line unchanged; GR17 c) at DR=90, columns 81-90 kept and 91-100
space filled) and `pb6070_rewrite_record_relative_past_description` (the tail kept; GR16 '44' at DR=115 for record
sequential; GR20 '44' at DR=121 for relative), each '44' through a USE procedure that RESUMEs.

**Finding R1-2 (low).** The comments and `docs/FILES_DESIGN.md` that still called the bound the descriptions' maximum now
name both cases, and `FileModel.RecordReadBound` quotes GR15's governing words and cites the PB5785 ruling.
