      *>--- conformance-case
      *> id: c13d-occurs-depending-inside-range-control
      *> rules: [SR-13.18.38.3-20, 2014-SR-13.18.38.2-20,
      *>     2002-SR-13.16.36.2-18, 1985-SR-VI.5.8.3-7]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-depending-inside-range: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D417C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c13d417.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 A PIC X(4).
           05 T PIC X OCCURS 1 TO 3 DEPENDING ON M.
       01  R2.
           05 FILLER PIC X(4).
           05 N PIC 9.
       WORKING-STORAGE SECTION.
       01  M PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
