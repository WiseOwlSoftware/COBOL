      *>--- conformance-case
      *> id: 2002-SR-13_16_52_2-5
      *> rules: [2002-SR-13.16.52.2-5, 2014-SR-13.18.54.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.52.2 SR5 (SUM clause). A refusal: the rule forbids
      *> line 19 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL2144 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMEXP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SUMEXP.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 9(3) VALUE 5.
       01  WS-B PIC 9(3) VALUE 7.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  DET-A COLUMN 1 PIC 9(3) SOURCE WS-A.
       01  TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC 9(5) SUM WS-A + DET-A.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
