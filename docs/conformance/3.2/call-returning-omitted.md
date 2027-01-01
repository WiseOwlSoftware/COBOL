---
cells: ["`call-returning-omitted`", "`CALL … RETURNING OMITTED`, `CALL … RETURNING NOTHING`: the program gives no value", "Micro Focus and GnuCOBOL", "flagged", "leave the phrase out"]
---
**The value of the called program is dropped.** The caller's `RETURN-CODE` stays as it was, where a CALL without the phrase leaves the called program's value in it (return-code). NOTHING is not reserved: a data
item of that name receives the value. OMITTED names no item here: the word is reserved from COBOL-2002 on, and COBOL-85 has no RETURNING phrase.
