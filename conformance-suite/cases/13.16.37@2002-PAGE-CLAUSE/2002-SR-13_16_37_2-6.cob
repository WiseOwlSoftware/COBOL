      *>--- conformance-case
      *> id: 2002-SR-13_16_37_2-6
      *> rules: [2002-SR-13.16.37.2-6, 2014-SR-13.18.39.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.37.2 SR6 (PAGE clause). A refusal: the rule forbids
      *> line 14 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL2386 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAGETEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES
           HEADING IS 0
           FIRST DETAIL IS 5
           LAST DETAIL IS 50
           FOOTING IS 55.
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
