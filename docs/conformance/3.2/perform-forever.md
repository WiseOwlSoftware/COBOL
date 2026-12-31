---
cells: ["`perform-forever`", "`PERFORM FOREVER … END-PERFORM` and `PERFORM procedure-name FOREVER`: a loop with no condition", "Micro Focus and GnuCOBOL", "flagged", "`PERFORM UNTIL EXIT` (§2023:14.9.28.4 GR11, COBOL-2023); before it, `PERFORM UNTIL` a condition that never becomes true"]
---
**PERFORM FOREVER is PERFORM UNTIL EXIT**: the statements run again until something in them leaves the loop, an `EXIT PERFORM` (COBOL-2002 on), a `GO TO` or the end of the program. It is accepted at every
edition, `UNTIL EXIT` itself only at COBOL-2023, which introduced it. As there, no TEST phrase and no VARYING phrase goes with it. The word is not reserved: in a program that declares FOREVER, a paragraph,
a data item or anything else, `PERFORM FOREVER` performs the paragraph and `PERFORM P FOREVER TIMES` takes the item.
