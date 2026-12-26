      *>--- conformance-case
      *> id: 2014-SR-13_18_22_2-2-control
      *> rules: [2002-SR-13.16.20.2-2, 2014-SR-13.18.22.2-2,
      *>    SR-13.18.22.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_22_2-2: the same program, and the
      *> file H has the externalized name TWO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UQFDFD2C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "a.dat".
           SELECT H ASSIGN TO "a.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F IS EXTERNAL AS "ONE".
       01  FR PIC X.
       FD  H IS EXTERNAL AS "TWO".
       01  HR PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
