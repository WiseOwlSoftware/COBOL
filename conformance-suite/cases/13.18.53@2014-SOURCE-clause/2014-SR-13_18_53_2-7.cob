      *>--- conformance-case
      *> id: 2014-SR-13_18_53_2-7
      *> rules: [2014-SR-13.18.53.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.53.2 SR7 (SOURCE clause). A refusal: the rule
      *> forbids line 15 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2142 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18a by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D53BI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "d53bi.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WN PIC S9(3) VALUE -5.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMNS ARE 1 5 PIC 9(3) SOURCES ARE (WN + 1) WN.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE RPT
           DISPLAY "OK"
           STOP RUN.
