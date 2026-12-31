---
cells: ["`call-giving`", "`CALL … GIVING identifier`; and a `RETURNING` or `GIVING` item for a program that has no RETURNING item of its own", "Micro Focus and GnuCOBOL", "flagged (GIVING)", "`CALL … RETURNING identifier` (§2023:14.9.4.2, COBOL-2002)"]
---
**GIVING is RETURNING**, at every edition. When the called program has a RETURNING item in its procedure division header, the two items follow the rules of the standard. When it has none, a numeric item gets
the value the called program left in `RETURN-CODE`, the value Micro Focus and GnuCOBOL give, and the caller's own `RETURN-CODE` stays as it was; an item of another class keeps its value.
