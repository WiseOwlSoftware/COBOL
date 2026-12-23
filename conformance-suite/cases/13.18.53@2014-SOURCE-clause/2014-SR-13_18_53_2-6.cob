      *>--- conformance-case
      *> id: 2014-SR-13_18_53_2-6
      *> rules: [2014-SR-13.18.53.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.53.2 SR6 (SOURCE clause). A refusal: the rule
      *> forbids line 18 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2013 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D53SK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "d53sk.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  CA PIC X(3) VALUE "AAA".
       01  CB PIC X(3) VALUE "BBB".
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DE.
           02  LINE PLUS 1 OCCURS 2 TIMES.
               03  GP OCCURS 3 TIMES STEP 8.
                   04  COLUMN 1 PIC X(3) OCCURS 2 TIMES STEP 4
                       SOURCES ARE CA CB CA CB.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE RPT
           DISPLAY "OK"
           STOP RUN.
