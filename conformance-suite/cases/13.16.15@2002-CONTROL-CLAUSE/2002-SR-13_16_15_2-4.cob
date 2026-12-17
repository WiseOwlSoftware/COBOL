      *>--- conformance-case
      *> id: 2002-SR-13_16_15_2-4
      *> rules: [2002-SR-13.16.15.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.15.2 SR4 (CONTROL clause). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1699 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWCTL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC X(4) VALUE "ABCD".
       01  WS-POS PIC 9 VALUE 1.
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY (WS-POS:2).
       01  DTL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(4) SOURCE WS-KEY.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DTL
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
