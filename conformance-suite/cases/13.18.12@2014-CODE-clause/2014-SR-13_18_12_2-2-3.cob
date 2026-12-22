      *>--- conformance-case
      *> id: 2014-SR-13_18_12_2-2-3
      *> rules: [2014-SR-13.18.12.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.12.2 SR2 (CODE clause). A refusal: the rule forbids
      *> line 15 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2713 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r11 by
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
       01  WS-CD.
           05  A PIC X.
           05  T PIC X OCCURS DYNAMIC CAPACITY IN C.
       REPORT SECTION.
       RD  R1 CODE WS-CD.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
