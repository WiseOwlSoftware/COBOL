      *>--- conformance-case
      *> id: pb1283-renames-entry-mid-record-ok
      *> rules: [GR-8.5.1.3.2-1, SR-13.18.45.3-2, 2014-SR-13.18.45.2-2,
      *>    2002-SR-13.16.43.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      * The control of pb1283-renames-entry-mid-record: the same program
      * without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2626D77BD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X(2) VALUE "AB".
          05 B PIC X(2) VALUE "CD".
       66 X1 RENAMES A.
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY "DONE"
           STOP RUN.
