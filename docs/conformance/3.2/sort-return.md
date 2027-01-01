---
cells: ["`sort-return`", "The special register `SORT-RETURN`", "IBM Enterprise COBOL, Micro Focus, GnuCOBOL", "flagged", "the FILE STATUS items of the USING and GIVING files (§2023:12.4.5.8) and a USE procedure (§2023:14.9.49)"]
---
**`SORT-RETURN` is a `PIC S9(9) COMP-5` item that says how the last SORT or MERGE ended: 0, or 16 when it failed.** It is found, read and written as `RETURN-CODE` is (return-code), with one difference: every
program of the run unit has the same one. A declaration of the program with that name, of whatever type, is what the name means.

- **0** is there at the start of the run unit and when each SORT or MERGE begins.
- **16** is there after a SORT or MERGE whose USING or GIVING file could not be opened, read or written. The file's own FILE STATUS item says why. Without a FILE STATUS item and a USE procedure the run unit ends as
  it does for every other I-O error.
- **A program that stores 16** in an input or output procedure ends the sort: the next `RELEASE` or `RETURN` of the procedure ends the SORT or MERGE statement, and the statement after it runs. That is IBM's rule.
  GnuCOBOL keeps the value and sorts on.

IBM describes the register as `PIC S9(4) BINARY`; the four bytes here are those of `RETURN-CODE`.
