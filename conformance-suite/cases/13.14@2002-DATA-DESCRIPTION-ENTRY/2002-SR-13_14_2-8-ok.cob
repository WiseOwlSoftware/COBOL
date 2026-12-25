      *>--- conformance-case
      *> id: 2002-SR-13_14_2-8-ok
      *> rules: [2002-SR-13.14.2-8, 2014-SR-13.16.2-8, SR-13.16.3-8]
      *> accept: {from: 2002}
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-13_14_2-8:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE BINARY-LONG.
       PROCEDURE DIVISION.
           MOVE 5 TO X
           DISPLAY "OK"
           STOP RUN.
