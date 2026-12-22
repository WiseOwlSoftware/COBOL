      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-7
      *> rules: [2002-SR-12.2.6.2-7, 2014-SR-12.3.6.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR7 (SPECIAL-NAMES paragraph). A refusal: the
      *> rule forbids line 17 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL2243 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MN3TEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CONSOLE IS CON-DEV.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "PRTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE.
       01  PRT-REC PIC X(20).
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT-FILE
           MOVE "HELLO" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING CON-DEV
           CLOSE PRT-FILE
           DISPLAY "DONE" UPON CON-DEV
           STOP RUN.
