      *>--- conformance-case
      *> id: controls-without-the-word-are
      *> rules: [2002-FMT-13.16.15.1, 2014-FMT-13.18.16.1,
      *>    FMT-13.18.16.2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.16.2 (§2014:13.18.16.1, §2002:13.16.15.1): the word
      *> ARE after CONTROLS is optional, as IS is after CONTROL. The RD
      *> entry has CONTROLS and three operands without it.
      *> The control footings show the levels: at the change of K2 the
      *> footing of K2 alone, at the end all of them from the lowest up.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLNOARE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ctlnoare.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  K1 PIC 9 VALUE 1.
       01  K2 PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROLS FINAL K1 K2.
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 9 SOURCE K2.
       01  F2 TYPE CF K2 LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "2".
       01  F1 TYPE CF K1 LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "1".
       01  F0 TYPE CF FINAL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U2 SECTION.
           USE BEFORE REPORTING F2.
       U2-P.
           DISPLAY "FOOTING K2".
       U1 SECTION.
           USE BEFORE REPORTING F1.
       U1-P.
           DISPLAY "FOOTING K1".
       U0 SECTION.
           USE BEFORE REPORTING F0.
       U0-P.
           DISPLAY "FOOTING FINAL".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           MOVE 2 TO K2
           GENERATE D1
           DISPLAY "END"
           TERMINATE R1
           CLOSE PRT
           STOP RUN.
