      *>--- conformance-case
      *> id: 2014-SR-13_18_53_2-4
      *> rules: [2014-SR-13.18.53.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.53.2 SR4 (SOURCE clause). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2144 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D53EX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "d53ex.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WN PIC S9(3) VALUE -5.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           03  D-A COLUMN 1 PIC 9(3) SOURCE WN.
           03  COLUMN 5 PIC 9(3) SOURCE D-A + 1.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE RPT
           DISPLAY "OK"
           STOP RUN.
