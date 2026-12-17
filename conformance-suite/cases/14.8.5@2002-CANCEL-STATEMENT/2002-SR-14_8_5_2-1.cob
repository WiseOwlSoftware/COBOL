      *>--- conformance-case
      *> id: 2002-SR-14_8_5_2-1
      *> rules: [2002-SR-14.8.5.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.5.2 SR1 (CANCEL statement). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1696 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CANTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PROG-NAME PIC X(8) VALUE "SUBPROG".
       01 PROG-NUM  PIC 9(8) VALUE 12345678.
       PROCEDURE DIVISION.
           CANCEL PROG-NUM.
           STOP RUN.
