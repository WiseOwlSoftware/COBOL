      *>--- conformance-case
      *> id: g2-exit-function-in-global-declarative-ok
      *> rules: [2002-SR-14.8.13.2-2, 2014-SR-14.9.13.2-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of g2-exit-function-in-global-declarative:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2EXN2F-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D1-P.
           EXIT FUNCTION.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           MOVE 7 TO R
           EXIT FUNCTION.
       END FUNCTION G2EXN2F-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXN2FD-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION G2EXN2F-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION G2EXN2F-C TO W.
           IF W = 7 DISPLAY "SEVEN".
           STOP RUN.
       END PROGRAM G2EXN2FD-C.
