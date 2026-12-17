      *>--- conformance-case
      *> id: 2002-SR-14_8_24_2-5
      *> rules: [2002-SR-14.8.24.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.24.2 SR5 (MOVE statement). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0819 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPCMOV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
           MOVE SPACE TO WS-NUM.
           DISPLAY WS-NUM.
           STOP RUN.
