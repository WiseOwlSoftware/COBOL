      *>--- conformance-case
      *> id: 2014-SR-14_9_6_2-1-ok
      *> rules: [2002-SR-14.8.6.2-1, 2014-SR-14.9.6.2-1, SR-14.9.6.3-1,
      *>    2002-GR-9.1.9-p1, 2014-GR-9.1.9-p1, GR-9.1.9-p1]
      *> accept: {from: 2002}
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_9_6_2-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCUN-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RCUN-C.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 REC.
          05 K PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           CLOSE F UNIT
           DISPLAY "DONE"
           STOP RUN.
