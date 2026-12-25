      *>--- conformance-case
      *> id: goback-in-global-reporting-declarative-ok
      *> rules: [SR-14.9.18.3-1, 2014-SR-14.9.17.2-1,
      *>    2002-SR-14.8.17.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of goback-in-global-reporting-declarative. The
      *> procedure of the USE statement with GLOBAL has a CONTINUE
      *> statement, and the GOBACK statement is in the procedure of a
      *> USE BEFORE REPORTING statement without GLOBAL. The program
      *> that has them is not called. Fails if it is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GBGREP-C.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "GOBACK IN DECLARATIVES"
           GOBACK.
       END PROGRAM GBGREP-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GBGREP-CS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRF ASSIGN TO "gbgrep.prt".
       DATA DIVISION.
       FILE SECTION.
       FD PRF REPORT IS R1.
       REPORT SECTION.
       RD R1.
       01 DET TYPE DETAIL.
          02 LINE PLUS 1.
             03 COLUMN 1 PIC X(3) VALUE "ABC".
       01 DET2 TYPE DETAIL.
          02 LINE PLUS 1.
             03 COLUMN 1 PIC X(3) VALUE "DEF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       G1 SECTION.
           USE GLOBAL BEFORE REPORTING DET.
       G1-P.
           CONTINUE.
       L1 SECTION.
           USE BEFORE REPORTING DET2.
       L1-P.
           GOBACK.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRF
           INITIATE R1
           GENERATE DET
           GENERATE DET2
           TERMINATE R1
           CLOSE PRF
           GOBACK.
       END PROGRAM GBGREP-CS.
