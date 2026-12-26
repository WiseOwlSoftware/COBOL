      *>--- conformance-case
      *> id: occurs-depending-counter-enters-the-table-control
      *> rules: [SR-13.18.38.3-20, 2014-SR-13.18.38.2-20,
      *>    2002-SR-13.16.36.2-18, 1985-SR-VI.5.8.3-7]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of occurs-depending-counter-enters-the-table: N
      *> has the positions 3 and 4, the last ones before the range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCDINTC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "ocdinto.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05  A PIC X(4).
           05  T PIC X OCCURS 1 TO 3 DEPENDING ON N.
       01  R2.
           05  FILLER PIC X(2).
           05  N PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
