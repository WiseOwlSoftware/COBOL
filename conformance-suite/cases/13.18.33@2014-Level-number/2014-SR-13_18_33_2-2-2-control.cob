      *>--- conformance-case
      *> id: 2014-SR-13_18_33_2-2-2-control
      *> rules: [2014-SR-13.18.33.2-2, 2002-SR-13.16.31.2-2,
      *>    SR-13.18.33.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_33_2-2-2: the same program without
      *> the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L2SDC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "l2sd.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  S-REC.
           49  S-FLD PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
