      *>--- conformance-case
      *> id: 2014-SR-13_18_14_2-8-5
      *> rules: [2014-SR-13.18.14.2-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.14.2 SR8 (COLUMN clause). A refusal: the rule
      *> forbids line 18 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2745 there; a compiler that accepts it fails.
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
               05  COLUMN PLUS 1 PIC X(12) VALUE "A"
                   PRESENT WHEN WS-ON = 1.
               05  COLUMN PLUS 1 PIC X(12) VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
