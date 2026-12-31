---
cells: ["`exit-program-returning`", "`EXIT PROGRAM RETURNING` / `GIVING value`, a literal or an identifier", "GnuCOBOL, Micro Focus", "flagged", "move the value to the RETURNING item of the PROCEDURE DIVISION header, then `EXIT PROGRAM` (§2023:14.9.14.2 has no RETURNING phrase; the header's is COBOL-2002 and later)"]
---
**The value goes where `GOBACK RETURNING`'s goes** (`goback-returning`): into the RETURNING item of the procedure division header, or, in a program with none, into `RETURN-CODE` (`return-code`), where the caller
finds it. The operand is asked the same questions and a scaled or floating one is truncated toward zero in the same way. The phrase stands directly after `PROGRAM`, before a RAISING phrase.

A program that no program called goes on with the next statement, as it does after every `EXIT PROGRAM` (§2023:14.9.14.4 GR2), and the value has been stored: `EXIT PROGRAM RETURNING 4. STOP RUN.` ends the run unit with exit
code 4. GnuCOBOL does the same.
