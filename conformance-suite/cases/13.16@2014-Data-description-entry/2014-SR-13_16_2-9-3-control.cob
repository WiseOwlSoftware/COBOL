      *>--- conformance-case
      *> id: 2014-SR-13_16_2-9-3-control
      *> rules: [2014-SR-13.16.2-9, SR-13.16.3-9, 2002-SR-13.14.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_16_2-9-3: the same program with a
      *> PICTURE clause; the literals go to A (1) and A (2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S9TFC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X(2) OCCURS 2 VALUES ARE "AB" "CD" FROM (1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A (1) "/" A (2)
           STOP RUN.
