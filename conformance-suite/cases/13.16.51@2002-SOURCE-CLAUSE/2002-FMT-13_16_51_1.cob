      *>--- conformance-case
      *> id: 2002-FMT-13_16_51_1
      *> rules: [2002-FMT-13.16.51.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.51.1 (SOURCE clause). A refusal: the rule forbids
      *> line 17 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL0001 there; a compiler that accepts it fails. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SRCTEST.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 9V9 VALUE 1.5.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 60 LINES.
       01  DTL TYPE IS DETAIL.
           05  LINE NUMBER IS 1.
               10  COLUMN 1 PIC 9 SOURCE IS ROUNDED WS-A.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DTL
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
