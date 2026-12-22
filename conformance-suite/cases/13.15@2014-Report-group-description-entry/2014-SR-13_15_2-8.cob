      *>--- conformance-case
      *> id: 2014-SR-13_15_2-8
      *> rules: [2014-SR-13.15.2-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.15.2 SR8 (Report group description entry). A refusal:
      *> the rule forbids line 16 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL2199 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r10 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R08DEEP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "r08deep.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1.
       01  DL TYPE DE LINE PLUS 1.
           05  GRP.
               10  LINE PLUS 1.
                   15  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE DL.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
