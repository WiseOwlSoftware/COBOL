      *>--- conformance-case
      *> id: g2-value-sr15-decimal-ws
      *> rules: [2002-SR-13.16.61.2-15, 2014-SR-13.18.63.2-16,
      *>    SR-13.18.63.3-19]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2-value-sr15-decimal-ws-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR19: "Subscript-1 and subscript-2 shall be
      *> integer numeric literals." (§2002:13.16.61.2 SR15 and
      *> §2014:13.18.63.2 SR16 say the same.)
      *> This leg: subscript-1 is a noninteger literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V15C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
<<         05 E PIC X OCCURS 4 VALUE "A" FROM (1.5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
