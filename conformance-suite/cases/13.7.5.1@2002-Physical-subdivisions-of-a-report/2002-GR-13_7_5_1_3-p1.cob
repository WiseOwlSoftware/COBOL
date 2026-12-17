      *>--- conformance-case
      *> id: 2002-GR-13_7_5_1_3-p1
      *> rules: [2002-GR-13.7.5.1.3-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.7.5.1.3 p1 (Physical subdivisions of a report). A
      *> refusal: the rule forbids line 13 of the program below, and
      *> WiseOwl refuses it at 2002 with COBOL2247 there; a compiler
      *> that accepts it fails. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 60 LINES.
       01  DTL TYPE IS DETAIL LINE NUMBER IS 1.
           05 COLUMN 1 PIC X(5).
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DTL
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
