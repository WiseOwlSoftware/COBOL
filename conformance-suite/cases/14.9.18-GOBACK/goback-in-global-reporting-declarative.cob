      *>--- conformance-case
      *> id: goback-in-global-reporting-declarative
      *> rules: [SR-14.9.18.3-1, 2014-SR-14.9.17.2-1,
      *>    2002-SR-14.8.17.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: goback-in-global-reporting-declarative-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.3 SR1 (§2014:14.9.17.2 SR1, §2002:14.8.17.2
      *> SR1): "The GOBACK statement shall not be specified in a
      *> declarative procedure for which the GLOBAL phrase is
      *> specified in the associated USE statement." The marked GOBACK
      *> is in the declarative procedure of a USE GLOBAL BEFORE
      *> REPORTING statement. Fails if the marked line is accepted in
      *> silence, as by a compiler that asks for GLOBAL in the
      *> file-exception format only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GBGREP.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "GOBACK IN DECLARATIVES"
           GOBACK.
       END PROGRAM GBGREP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GBGREPS.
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
<<         GOBACK.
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
       END PROGRAM GBGREPS.
