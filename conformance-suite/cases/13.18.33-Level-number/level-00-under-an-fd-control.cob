      *>--- conformance-case
      *> id: level-00-under-an-fd-control
      *> rules: [2002-SR-13.16.31.2-2, 2014-SR-13.18.33.2-2,
      *>    SR-13.18.33.3-2, 1985-SR-VI.5.7.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of level-00-under-an-fd: the same program without
      *> the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVFD00C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "lvfd00.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05  R-FLD PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
