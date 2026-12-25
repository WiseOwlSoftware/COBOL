      *>--- conformance-case
      *> id: g2-exit-raising-last-function-outside-decl-ok
      *> rules: [2002-SR-14.8.13.2-6, 2014-SR-14.9.13.2-6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of g2-exit-raising-last-function-outside-decl:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2EXN63F-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC X(4).
       PROCEDURE DIVISION RETURNING LR.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
       D1-P.
           EXIT FUNCTION RAISING LAST EXCEPTION.
       END DECLARATIVES.
       M-S SECTION.
       MS-P.
           MOVE "GOOD" TO LR.
           EXIT FUNCTION.
       END FUNCTION G2EXN63F-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXN63D-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION G2EXN63F-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION G2EXN63F-C TO W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM G2EXN63D-C.
