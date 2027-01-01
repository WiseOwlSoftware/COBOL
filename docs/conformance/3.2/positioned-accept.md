---
cells: ["`positioned-accept`", "`ACCEPT` of a data item at a screen position, with the options AUTO, SECURE, UPDATE, FULL, REQUIRED and others; `ACCEPT … WITH CONVERSION`", "Micro Focus and GnuCOBOL", "flagged", "a screen item of the SCREEN SECTION with a TO or USING clause (§2023:14.9.1.2)"]
---
**The item is one input field of the screen**, described as the item is, with the position, the attributes and the clearing of positioned-display. The keys, the check of a numeric field, the transfer, ON EXCEPTION, CRT STATUS and
CURSOR are those of ACCEPT of a screen item.

- **The field starts empty**, and Enter with nothing typed gives spaces, or 0 in a numeric item. With `UPDATE` it starts with the item's value and gives that back.
- **Options**: AUTO (AUTO-SKIP, AUTOTERMINATE) ends the statement when the field is full, SECURE (NO-ECHO, OFF) shows nothing of what is typed, FULL (LENGTH-CHECK) and REQUIRED (EMPTY-CHECK) are the clauses of the screen description,
  and PROMPT, TAB and CONVERSION are accepted and do nothing: a number is always converted.
- **When no key ends the statement**, because there is no keyboard or its input is at an end, the item keeps its value, and ON EXCEPTION runs (CRT status 9001).
- **`ACCEPT X WITH CONVERSION`** with no position and no other option is ACCEPT from the device: a line of the standard input.

A floating-point item or a dynamic-length item cannot be the field (COBOL9851), for neither has a number of positions of its own. Not supported, and refused: `TIMEOUT`, `UPPER`, `LOWER`, `PROMPT CHARACTER IS`, `SIZE`, `CONTROL` and `ON ESCAPE`.
