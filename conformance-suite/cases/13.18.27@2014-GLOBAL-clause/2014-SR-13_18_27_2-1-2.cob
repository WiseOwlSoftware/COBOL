      *>--- conformance-case
      *> id: 2014-SR-13_18_27_2-1-2
      *> rules: [2014-SR-13.18.27.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.27.2 SR1 (GLOBAL clause). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0001 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Refused: GLOBAL on a level-1 report group entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-F ASSIGN TO "d1.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT-F REPORT IS R.
       REPORT SECTION.
       RD R.
       01 D TYPE DE LINE PLUS 1 GLOBAL.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
