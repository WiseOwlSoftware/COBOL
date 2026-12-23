      *>--- conformance-case
      *> id: 2014-FMT-13_18_28_1
      *> rules: [2014-FMT-13.18.28.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.28.1 (GROUP INDICATE clause). A refusal: the rule
      *> forbids line 17 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0001 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r36 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2014-FMT-13.18.28.1: GROUP is the required word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "f.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F REPORT IS R.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       REPORT SECTION.
       RD R PAGE LIMIT 10 LINES FIRST DETAIL 2.
       01 D TYPE DETAIL.
         02 LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "A" INDICATE.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           INITIATE R.
           GENERATE D.
           TERMINATE R.
           CLOSE F.
           DISPLAY "OK".
           STOP RUN.
