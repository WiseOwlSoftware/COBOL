      *>--- conformance-case
      *> id: occurs-depending-counter-in-the-last-byte-control
      *> rules: [2002-SR-13.16.36.2-18, 2014-SR-13.18.38.2-20,
      *>    SR-13.18.38.3-20]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of occurs-depending-counter-in-the-last-byte: the
      *> same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCDLSTC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "ocdlst.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 A PIC X(4).
           05 T PIC X OCCURS 1 TO 3 DEPENDING ON N4.
       01  R2.
           05 FILLER PIC X(3).
           05 N4 PIC 9.
           05 FILLER PIC X(2).
           05 N7 PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
