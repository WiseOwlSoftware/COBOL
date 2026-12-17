      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-14
      *> rules: [2002-SR-13.16.55.2-14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR14 (TYPE clause). A refusal: the rule
      *> forbids line 19 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2749 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWTEST.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC X(4) VALUE "AAAA".
       REPORT SECTION.
       RD  RPT
           CONTROL IS WS-KEY.
       01  TYPE CONTROL FOOTING WS-KEY.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(4) SOURCE WS-KEY.
       01  TYPE CONTROL FOOTING WS-KEY.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(4) VALUE "END ".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
