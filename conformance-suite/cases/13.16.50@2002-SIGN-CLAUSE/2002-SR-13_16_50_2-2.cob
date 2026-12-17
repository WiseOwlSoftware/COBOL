      *>--- conformance-case
      *> id: 2002-SR-13_16_50_2-2
      *> rules: [2002-SR-13.16.50.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.50.2 SR2 (SIGN clause). A refusal: the rule forbids
      *> line 5 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL2422 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM PIC S9(4) USAGE BINARY SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION.
           MOVE -12 TO WS-NUM
           DISPLAY WS-NUM
           STOP RUN.
