      *>--- conformance-case
      *> id: 2002-SR-13_7_4-p2
      *> rules: [2002-SR-13.7.4-p2, 2014-SR-13.8.4-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.7.4 p2 (Report section). A refusal: the rule forbids
      *> line 15 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL2247 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPT1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(5) VALUE "HELLO".
       01  RH-GRP.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(5) VALUE "TITLE".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DTL
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
