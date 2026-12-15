## The 1985 suite writes the Communication and Debug format alternatives its points owed

`suite_slices.py PB7035` owed 128 coverage points: 118 in the Communication description entry's three formats
(§1985:XIV.2.2.2), 5 in SEND format 2 and 5 in USE FOR DEBUGGING. Four new tests credit 50 of them (points 128 to 78; the
85 suite's total 326 to 276).

The CD tests are written in the printed order the matcher reads, which is also the order the standard prints. Format 2's
optional words (FOR, IS, SYMBOLIC, TIMES) and its five bracketed clauses are each left out in a CD with no record
following; a CD followed by a level 01 record is not credited, since the points matcher drops trailing entries for a file
description and not for a communication description entry, so each credited CD stands alone and the record layouts of
GR2, GR16 and GR24 are read back through other CDs of the program. Formats 1 and 3 are written with the second option, the
series of data-names (FOR INITIAL, FOR, neither), and with clauses and records; the series items' implicit descriptions are
shown by what a MOVE keeps of a value too long for them. The debugging test writes the optional words REFERENCES and OF of
`[ALL REFERENCES OF] identifier-1` in all four combinations and the bare identifier, and shows GR5 (every referencing
statement) against GR6 (a statement that changes the item).

The 78 points left are written by no legal program, because the catalog's trees read three figures out of order:
formats 1 and 3 hold the series of data-names as required and after the clauses it replaces (so a clause's `written`
event needs clauses and series together), format 2 puts INDEXED BY before TABLE OCCURS (the figure prints it on the line
below, which the column reading made a sequence), and SEND format 2 holds `WITH identifier-2` and `WITH ESI` as one
sequence (a level-2 box read as a group). `reachable.py` derives the witness of each from the tree alone and so cannot see
that it is no COBOL. Regenerating the catalog changes its digest and so every test's record; that is the operator's.

All four tests pass in WiseOwl (process and in-process, partitions 11 to 14: 1032 passed). GnuCOBOL 3.2.0 refuses them at the
Communication Section (`gnucobol-nonconformance`, §1985:XIV.2.2.3 SR1). Re-recorded: `conformance-suite/wiseowl/points/` for
the four tests only.
