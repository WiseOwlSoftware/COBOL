      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-3-3
      *> rules: [SR-13.18.63.3-3, 2014-SR-13.18.63.2-3,
      *>    2002-SR-13.16.61.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_63_2-3-2-control
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.2 SR3 (§2002:13.16.61.2 SR3 says the same, and
      *> §2023:13.18.63.3 SR3 adds the numeric-edited item): "If a
      *> signed numeric literal is specified, the subject of the entry
      *> shall be a signed numeric data item."
      *> The literal of the FALSE phrase has a sign and the item N has
      *> none; the value 5 is within the range of the picture. Fails if
      *> the literal of the FALSE phrase is not checked for a sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALFALSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3).
<<        88 LOW-N VALUE 1 WHEN SET TO FALSE IS +5.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
