      *>--- conformance-case
      *> id: g2-value-sr16-max-ws
      *> rules: [2002-SR-13.16.61.2-16, 2014-SR-13.18.63.2-17,
      *>    SR-13.18.63.3-20]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2-value-sr16-max-ws-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR20: "In one FROM phrase, there shall be one
      *> subscript-1 specified for each OCCURS clause for the subject of
      *> the entry or superordinate to that entry ... Each instance of
      *> subscript-1 shall not exceed the maximum number of occurrences
      *> specified in the OCCURS clause associated with that instance."
      *> (§2002:13.16.61.2 SR16 and §2014:13.18.63.2 SR17 say the same.)
      *> This leg: subscript-1 (5) exceeds the four occurrences of E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V16C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
<<         05 E PIC X OCCURS 4 VALUE "A" FROM (5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
