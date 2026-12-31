---
cells: ["`stop-run-value`", "`STOP RUN` with a value: `STOP RUN 4`, `STOP RUN CODE-ITEM`, `STOP RUN RETURNING value`, `STOP RUN GIVING value`", "GnuCOBOL, Micro Focus", "flagged", "`STOP RUN WITH NORMAL STATUS value` (§2023:14.9.42.2; COBOL-2002 and later)"]
---
**The value is the exit code**, by the mapping of `WITH NORMAL STATUS value` (§7 item 192): it is truncated toward zero to an integer and kept to the 32-bit range. The value is a literal or an identifier that a
`MOVE` to an integer item takes (§2023:14.9.25.3); an index, object or pointer operand is refused (COBOL0809) and so is a boolean one (COBOL0819). `RETURNING` and `GIVING` are the same and may be
left out. The phrase is written instead of a status phrase: `STOP RUN 4 WITH ERROR STATUS` is refused. `STOP` with no `RUN` and a literal is the 1985 statement that waits for the operator and is not changed.

A value alone on the line after `STOP RUN` is the value where the program declares it as data, where it is `RETURN-CODE` and where it is a number that no `PERFORM` or `GO TO` names. Any other word there with a period after it is the next paragraph's
header, and the period missing after `STOP RUN` is reported (COBOL0307).
