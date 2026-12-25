      *>--- conformance-case
      *> id: pb1283-renames-thru-precedes-ok
      *> rules: [SR-13.18.45.3-11, 2014-SR-13.18.45.2-11,
      *>    2002-SR-13.16.43.2-10, 1985-SR-VI.5.11.3-8]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      * The control of pb1283-renames-thru-precedes: the same program
      * without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2AF5264CB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 G.
             10 A PIC X(2) VALUE "AB".
             10 B PIC X(2) VALUE "CD".
             10 D PIC X(2) VALUE "GH".
          05 C PIC X(2) VALUE "EF".
       66 X1 RENAMES B THRU C.
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY "DONE"
           STOP RUN.
