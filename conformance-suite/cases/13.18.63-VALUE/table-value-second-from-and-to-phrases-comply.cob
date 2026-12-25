      *>--- conformance-case
      *> id: table-value-second-from-and-to-phrases-comply
      *> rules: [SR-13.18.63.3-20, 2014-SR-13.18.63.2-17,
      *>    2002-SR-13.16.61.2-16, SR-13.18.63.3-21,
      *>    2014-SR-13.18.63.2-18, 2002-SR-13.16.61.2-17]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of table-value-second-from-phrase-too-large and
      *> table-value-second-to-phrase-too-large: no subscript exceeds
      *> 3. T1 is A, A, B and T2 is A, B, B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M52FTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 T1 PIC X OCCURS 3
              VALUES "A" FROM (1) TO (2) "B" FROM (3).
       01 G2.
          05 T2 PIC X OCCURS 3
              VALUES "A" FROM (1) TO (1) "B" FROM (2) TO (3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY G1
           DISPLAY G2
           STOP RUN.
