      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-22
      *> rules: [2002-SR-13.16.61.2-22]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR22 (VALUE clause). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1746 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-X PIC X(5) VALUE "HELLO".
       REPORT SECTION.
       RD  RPT.
       01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  D-FLD COLUMN 1 PIC X(5) SOURCE WS-X.
               88  D-OK VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DETAIL-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
