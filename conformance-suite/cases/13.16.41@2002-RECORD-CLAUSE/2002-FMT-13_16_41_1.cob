      *>--- conformance-case
      *> id: 2002-FMT-13_16_41_1
      *> rules: [2002-FMT-13.16.41.1, 2014-FMT-13.18.43.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.41.1 (RECORD clause). A refusal: the rule forbids
      *> line 11 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1970 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F1DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           RECORD CONTAINS 10 TO 20 DEPENDING ON WS-LEN.
       01  F1-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 9(4) VALUE 20.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
