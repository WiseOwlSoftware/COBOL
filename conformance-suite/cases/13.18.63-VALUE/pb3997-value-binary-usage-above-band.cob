*>--- conformance-case
*> id: pb3997-value-binary-usage-above-band
*> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
*>    2002-SR-13.16.61.2-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb3997-value-binary-usage-above-band-ok
*> requires: [A.3-16]
*> source-format: free
*>---
      *> §2023:13.18.63.3 SR2: "If the category of the subject of the entry
      *> is numeric, all literals in the VALUE clause shall be numeric and
      *> shall be permissible values within the range indicated by the
      *> PICTURE clause or the USAGE clause. The values specified shall be
      *> representable exactly in the subject of the entry, without
      *> truncation of leading or trailing nonzero digits, except under the
      *> following circumstances" (§2002:13.16.61.2 SR2 states the same and
      *> adds that a position of the symbol P holds zero).
      *> This leg: a value above the range the USAGE clause indicates
      *> (BINARY-CHAR is signed, its range ends at 127).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3997ABOVE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 BC USAGE BINARY-CHAR VALUE 255. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "DONE"
    STOP RUN.
