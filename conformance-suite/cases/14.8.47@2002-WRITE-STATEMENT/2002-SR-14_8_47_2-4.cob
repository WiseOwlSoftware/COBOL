      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-4
      *> rules: [2002-SR-14.8.47.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.2 SR4 (WRITE statement). A refusal: the rule
      *> forbids line 15 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL6827 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTSR4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "WRTSR4.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-X PIC X(10) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT OUT-FILE
           WRITE OUT-REC FROM OUT-REC
           CLOSE OUT-FILE
           STOP RUN.
