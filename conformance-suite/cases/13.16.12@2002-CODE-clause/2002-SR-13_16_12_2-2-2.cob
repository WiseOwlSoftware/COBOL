      *>--- conformance-case
      *> id: 2002-SR-13_16_12_2-2-2
      *> rules: [2002-SR-13.16.12.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.12.2 SR2 (CODE clause). A refusal: the rule forbids
      *> line 16 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL2713 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODETEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT-1.
       WORKING-STORAGE SECTION.
       01  WS-CODE-X PIC X(2) VALUE "AB".
       01  WS-CODE-N PIC 9(2) VALUE 12.
       REPORT SECTION.
       RD  RPT-1
           CODE WS-CODE-N.
       01  DETAIL-LINE TYPE DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT-1
           GENERATE DETAIL-LINE
           TERMINATE RPT-1
           CLOSE RPT-FILE
           STOP RUN.
