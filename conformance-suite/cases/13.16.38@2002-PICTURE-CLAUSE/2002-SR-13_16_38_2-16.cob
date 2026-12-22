      *>--- conformance-case
      *> id: 2002-SR-13_16_38_2-16
      *> rules: [2002-SR-13.16.38.2-16, 2014-SR-13.18.40.2-17]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR16 (PICTURE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1934 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICVDOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99V.99.
       PROCEDURE DIVISION.
           MOVE 12.34 TO WS-A
           DISPLAY WS-A
           STOP RUN.
