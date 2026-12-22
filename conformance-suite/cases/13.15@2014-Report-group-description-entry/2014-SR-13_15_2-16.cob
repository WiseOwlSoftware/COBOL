      *>--- conformance-case
      *> id: 2014-SR-13_15_2-16
      *> rules: [2014-SR-13.15.2-16]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.15.2 SR16 (Report group description entry). A refusal:
      *> the rule forbids line 20 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL1559 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r10 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R16SUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "r16sum.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1.
       01  DL TYPE DE.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC 9 SOURCE WS-A.
       01  FTR TYPE RF.
           05  LINE PLUS 1.
               10  SC COLUMN 1 PIC 99 SUM WS-A.
           05  LINE PLUS 1 PRESENT WHEN SC > 0.
               10  COLUMN 1 PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE DL.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
