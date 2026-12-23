      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-15
      *> rules: [2002-SR-14.8.47.2-15, 2014-SR-14.9.47.2-15]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.2 SR15 (WRITE statement). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL7737 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADVNEG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "PRTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD PRT-FILE.
       01 PRT-REC PIC X(20).
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT-FILE.
           MOVE "HELLO" TO PRT-REC.
           WRITE PRT-REC AFTER ADVANCING -1 LINES.
           CLOSE PRT-FILE.
           STOP RUN.
