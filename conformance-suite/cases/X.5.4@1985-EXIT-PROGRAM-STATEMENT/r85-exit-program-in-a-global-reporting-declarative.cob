      *>--- conformance-case
      *> id: r85-exit-program-in-a-global-reporting-declarative
      *> rules: [1985-SR-X.5.4.3-2, 1985-GR-X.5.4.4-4]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the statement and the GLOBAL phrase are in the text"}
      *> control: r85-exit-program-in-a-global-reporting-declarative-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:X.5.4.3 SR2: "The EXIT PROGRAM statement must not appear
      *> in a declarative procedure in which the GLOBAL phrase is
      *> specified." §1985:X.5.4.4 GR4: it "must not be executed while
      *> executing within the range of a declarative procedure in which
      *> the GLOBAL phrase is specified".
      *> The declarative is USE GLOBAL BEFORE REPORTING, and the
      *> GENERATE statement executes it. The control
      *> has the same EXIT PROGRAM and no GLOBAL phrase.
      *> Fails if only the USE GLOBAL statement for input-output errors
      *> is looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R10XGM.
       PROCEDURE DIVISION.
       M-P.
           CALL "R10XGS".
           DISPLAY "BACK".
           STOP RUN.
       END PROGRAM R10XGM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R10XGS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "R10XGS.PRT".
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
           USE GLOBAL BEFORE REPORTING DET.
       D1-P.
           DISPLAY "DECLARATIVE".
       EX-P.
<<         EXIT PROGRAM.
       END DECLARATIVES.
       M SECTION.
       S-P.
           OPEN OUTPUT P.
           INITIATE RP.
           GENERATE DET.
           TERMINATE RP.
           CLOSE P.
           EXIT PROGRAM.
       END PROGRAM R10XGS.
