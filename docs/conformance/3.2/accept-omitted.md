---
cells: ["`accept-omitted`", "`ACCEPT OMITTED [END-ACCEPT]`: the run unit waits until the operator presses the Enter key", "GnuCOBOL", "flagged", "`ACCEPT` into an item the program does not use otherwise (§2023:14.9.1)"]
---
**ACCEPT OMITTED reads one line of the standard input and discards it.** At the end of the input there is nothing to wait
for and the program goes on. `END-ACCEPT` may follow from COBOL-2002 on.
