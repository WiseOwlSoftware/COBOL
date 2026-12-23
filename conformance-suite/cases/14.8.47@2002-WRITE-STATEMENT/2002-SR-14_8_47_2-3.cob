      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-3
      *> rules: [2002-SR-14.8.47.2-3, 2014-SR-14.9.47.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.2 SR3 (WRITE statement). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1720 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "RELF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RELF.
       01  REL-REC PIC X(10).
       PROCEDURE DIVISION.
           OPEN OUTPUT RELF
           MOVE "ABC" TO REL-REC
           WRITE REL-REC AFTER ADVANCING 1 LINE
           CLOSE RELF
           STOP RUN.
