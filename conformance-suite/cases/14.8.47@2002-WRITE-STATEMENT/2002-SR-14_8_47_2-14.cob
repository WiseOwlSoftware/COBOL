      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-14
      *> rules: [2002-SR-14.8.47.2-14, 2014-SR-14.9.47.2-14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.2 SR14 (WRITE statement). A refusal: the rule
      *> forbids line 18 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2365 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTADV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "WRTADV.OUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD OUT-FILE.
       01 OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 N-INT PIC 9 VALUE 1.
       01 N-DEC PIC 9V9 VALUE 1.5.
       PROCEDURE DIVISION.
           OPEN OUTPUT OUT-FILE.
           MOVE "HELLO" TO OUT-REC.
           WRITE OUT-REC AFTER ADVANCING N-DEC LINES.
           CLOSE OUT-FILE.
           STOP RUN.
