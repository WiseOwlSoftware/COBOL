      *>--- conformance-case
      *> id: 2014-SR-13_15_2-11-3-control
      *> rules: [2014-SR-13.15.2-11, SR-13.15.3-11,
      *>     2002-SR-13.13.2-11]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_15_2-11-3: the same program with
      *> the violation removed. It compiles and prints its line.
      *> §2014:13.15.2 SR11 (Report group description entry). A refusal:
      *> the rule forbids line 15 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL2247 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r10 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11SRC-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "r11src.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1.
       01  DL TYPE DE.
           05  LINE PLUS 1.
               10  COLUMN 9 PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE DL.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
