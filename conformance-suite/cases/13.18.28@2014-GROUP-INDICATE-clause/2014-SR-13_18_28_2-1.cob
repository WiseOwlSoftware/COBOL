      *>--- conformance-case
      *> id: 2014-SR-13_18_28_2-1
      *> rules: [2014-SR-13.18.28.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.28.2 SR1 (GROUP INDICATE clause). A refusal: the
      *> rule forbids line 16 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2247 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Refused: GROUP INDICATE on a group entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-F ASSIGN TO "d28.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT-F REPORT IS R.
       WORKING-STORAGE SECTION.
       01 WA PIC X VALUE "A".
       REPORT SECTION.
       RD R.
       01 DA TYPE DETAIL.
          02 LINE PLUS 1 GROUP INDICATE.
             03 COLUMN 1 PIC X SOURCE WA.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
