      *>--- conformance-case
      *> id: r85-exit-program-in-a-global-reporting-declarative-control
      *> rules: [1985-SR-X.5.4.3-2, 1985-GR-X.5.4.4-4]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> r85-exit-program-in-a-global-reporting-declarative: the USE
      *> BEFORE REPORTING statement has no GLOBAL phrase, so the rules
      *> allow EXIT PROGRAM in its procedure. The GENERATE statement
      *> executes the declarative, whose EXIT PROGRAM returns control
      *> to the calling program: DECLARATIVE is printed, then BACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R10XCM.
       PROCEDURE DIVISION.
       M-P.
           CALL "R10XCS".
           DISPLAY "BACK".
           STOP RUN.
       END PROGRAM R10XCM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R10XCS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "R10XCS.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  P GLOBAL REPORT IS RP.
       REPORT SECTION.
       RD  RP GLOBAL.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "BODY".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE BEFORE REPORTING DET.
       D1-P.
           DISPLAY "DECLARATIVE".
       EX-P.
           EXIT PROGRAM.
       END DECLARATIVES.
       M SECTION.
       S-P.
           OPEN OUTPUT P.
           INITIATE RP.
           GENERATE DET.
           TERMINATE RP.
           CLOSE P.
           EXIT PROGRAM.
       END PROGRAM R10XCS.
