      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-13
      *> rules: [2002-SR-14.8.47.2-13, 2014-SR-14.9.47.2-13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.2 SR13 (WRITE statement). A refusal: the rule
      *> forbids line 19 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0862 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           C01 IS TOP-OF-FORM.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "PRTOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 20 LINES.
       01  PRT-REC PIC X(20).
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT-FILE
           MOVE "HELLO" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING TOP-OF-FORM
           CLOSE PRT-FILE
           STOP RUN.
