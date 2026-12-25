      *>--- conformance-case
      *> id: pb1284-renames-odo-in-range-ok
      *> rules: [SR-13.18.45.3-8, 2014-SR-13.18.45.2-8,
      *>    2002-SR-13.16.43.2-7, 1985-SR-VI.5.11.3-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      * The control of pb1284-renames-odo-in-range: the same program
      * without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C21453A481.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 R.
          05 A PIC X(2) VALUE "AB".
          05 G.
             10 T PIC X OCCURS 3.
       66 X2 RENAMES A THRU G.
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY "DONE".
           STOP RUN.
