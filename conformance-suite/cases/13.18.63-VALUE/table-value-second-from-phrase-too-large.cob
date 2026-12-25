      *>--- conformance-case
      *> id: table-value-second-from-phrase-too-large
      *> rules: [SR-13.18.63.3-20, 2014-SR-13.18.63.2-17,
      *>    2002-SR-13.16.61.2-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: table-value-second-from-and-to-phrases-comply
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR20 (§2002:13.16.61.2 SR16 and
      *> §2014:13.18.63.2 SR17 say the same): "Each instance of
      *> subscript-1 shall not exceed the maximum number of occurrences
      *> specified in the OCCURS clause associated with that instance."
      *> T1 has 3 occurrences; the first FROM phrase of its VALUE
      *> clause complies and the second names occurrence 4. Fails if
      *> only the first FROM phrase is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M52FR2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
<<        05 T1 PIC X OCCURS 3
              VALUES "A" FROM (1) TO (2) "B" FROM (4).
       01 G2.
          05 T2 PIC X OCCURS 3
              VALUES "A" FROM (1) TO (1) "B" FROM (2) TO (3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY G1
           DISPLAY G2
           STOP RUN.
