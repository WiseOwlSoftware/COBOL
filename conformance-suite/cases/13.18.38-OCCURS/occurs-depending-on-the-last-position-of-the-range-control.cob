      *>--- conformance-case
      *> id: occurs-depending-on-the-last-position-of-the-range-control
      *> rules: [SR-13.18.38.3-20, 2014-SR-13.18.38.2-20,
      *>    2002-SR-13.16.36.2-18, 1985-SR-VI.5.8.3-7]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> occurs-depending-on-the-last-position-of-the-range: the count
      *> is M, in position 8, the first after the range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODOLASTC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "odolastf.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05  A PIC X(4).
           05  T PIC X OCCURS 1 TO 3 DEPENDING ON M.
       01  R2.
           05  FILLER PIC X(6).
           05  N PIC 9.
           05  M PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RANGE"
           STOP RUN.
