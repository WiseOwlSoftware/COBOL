      *>--- conformance-case
      *> id: 2014-SR-13_18_14_2-6
      *> rules: [2014-SR-13.18.14.2-6, 2002-SR-13.16.14.2-6,
      *>    SR-13.18.14.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_column_equal_to_page_width
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.14.2 SR6 (COLUMN clause). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2710 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "r.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 20 COLUMNS.
       01  D1 TYPE DE.
           03  LINE PLUS 1.
<<             05  COLUMN PLUS 21 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
