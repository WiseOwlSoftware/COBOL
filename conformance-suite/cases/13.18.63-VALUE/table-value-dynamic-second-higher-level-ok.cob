      *>--- conformance-case
      *> id: table-value-dynamic-second-higher-level-ok
      *> rules: [SR-13.18.63.3-23, 2014-SR-13.18.63.2-20]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> The control of table-value-dynamic-second-higher-level: the
      *> subscripts of both higher levels are equal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VHC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  H1 OCCURS 2.
               10  R1 OCCURS 2.
       15 T1 PIC X OCCURS DYNAMIC VALUE "A" FROM (1 1 1) TO (1 1 3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY T1 (1 1 1) T1 (1 1 3).
           STOP RUN.
