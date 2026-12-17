      *>--- conformance-case
      *> id: 2002-SR-13_16_51_2-4
      *> rules: [2002-SR-13.16.51.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.51.2 SR4 (SOURCE clause). A refusal: the rule
      *> forbids line 18 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2144 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRC4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SRC4.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9(3) VALUE 7.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  D-A COLUMN 1 PIC 9(3) SOURCE WS-N.
               10  COLUMN 5 PIC 9(3) SOURCE D-A.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
