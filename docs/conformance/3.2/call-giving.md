---
cells: ["`call-giving`", "`CALL … GIVING identifier`; and a `RETURNING` or `GIVING` item for a program that has no RETURNING item of its own", "Micro Focus and GnuCOBOL", "flagged (GIVING)", "`CALL … RETURNING identifier` (§2023:14.9.4.2, COBOL-2002)"]
---
**GIVING is RETURNING**, at every edition. When the called program has a RETURNING item in its procedure division header, the two items follow the rules of the standard. When it has none, a numeric or
numeric-edited item gets the value the called program left in `RETURN-CODE`, the value Micro Focus and GnuCOBOL give, by the rules of a MOVE, and the caller's own `RETURN-CODE` stays as it was.

An item of another class can hold no number. When the called program stands in the same source text, `GIVING` such an item is refused (COBOL9852), as GnuCOBOL refuses it. When it does not, the compiler cannot know whether it has a
RETURNING item: if it has none, the item keeps its value, and the value is in the caller's `RETURN-CODE`, as after a CALL without the phrase. `RETURNING`, the standard's phrase, is never refused for this, for the standard leaves it to
the execution of the CALL (§2023:14.9.4.4 GR3d).
