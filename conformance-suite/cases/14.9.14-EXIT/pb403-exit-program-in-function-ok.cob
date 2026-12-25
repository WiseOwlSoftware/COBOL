      *>--- conformance-case
      *> id: pb403-exit-program-in-function-ok
      *> rules: [2002-SR-14.8.13.2-7, 2014-SR-14.9.13.2-7,
      *>    SR-14.9.14.3-7]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of pb403-exit-program-in-function:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UXSR07-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R-VAL   PIC 9(4).
       PROCEDURE DIVISION RETURNING R-VAL.
       F-MAIN.
           MOVE 14 TO R-VAL.
           EXIT FUNCTION.
       END FUNCTION UXSR07-C.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB403NEG3-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UXSR07-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-X    PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION UXSR07-C TO WS-X.
           IF WS-X = 14 DISPLAY "X IS 14".
           STOP RUN.
       END PROGRAM PB403NEG3-C.
