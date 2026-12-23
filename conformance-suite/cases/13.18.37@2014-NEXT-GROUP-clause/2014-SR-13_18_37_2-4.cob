      *>--- conformance-case
      *> id: 2014-SR-13_18_37_2-4
      *> rules: [2014-SR-13.18.37.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.37.2 SR4 (NEXT GROUP clause). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2284 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGSR4REPORTFOOTING.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "NG-SR4-R.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES FIRST DETAIL 5
           LAST DETAIL 14 FOOTING 16.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "X".
       01  RFG TYPE RF NEXT GROUP PLUS 1.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
