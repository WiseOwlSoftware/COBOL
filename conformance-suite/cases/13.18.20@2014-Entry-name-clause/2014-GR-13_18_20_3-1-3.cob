      *>--- conformance-case
      *> id: 2014-GR-13_18_20_3-1-3
      *> rules: [2014-GR-13.18.20.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.20.3 GR1 (Entry-name clause). A refusal: the rule
      *> forbids line 19 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0001 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RQ1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "rq1.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       01  WN PIC 9 VALUE 5.
       REPORT SECTION.
       RD  R CONTROL FINAL PAGE LIMIT 10 LINES HEADING 1 FIRST DETAIL 3.
       01  D1 TYPE DE.
           03  LINE 3.
               05  FILLER COLUMN 1 PIC 9 SOURCE WN.
       01  TYPE CF FINAL.
           03  LINE 5.
               05  COLUMN 1 PIC 99 SUM FILLER.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE D1.
           TERMINATE R.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
