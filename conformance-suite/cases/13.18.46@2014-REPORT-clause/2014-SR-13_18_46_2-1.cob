      *>--- conformance-case
      *> id: 2014-SR-13_18_46_2-1
      *> rules: [2014-SR-13.18.46.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.46.2 SR1 (REPORT clause). A refusal: the rule
      *> forbids line 26 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2714 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R38OUT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPO ASSIGN TO "r38o.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPO GLOBAL REPORT IS RPT.
       REPORT SECTION.
       RD RPT GLOBAL.
       01 DO TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "O".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R38IN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPI ASSIGN TO "r38i.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPI REPORT IS RPT.
       PROCEDURE DIVISION.
       B-PARA.
           EXIT PROGRAM.
       END PROGRAM R38IN.
       END PROGRAM R38OUT.
