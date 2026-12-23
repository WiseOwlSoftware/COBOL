      *>--- conformance-case
      *> id: 2002-SR-13_16_38_2-19
      *> rules: [2002-SR-13.16.38.2-19, 2014-SR-13.18.40.2-20]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR19 (PICTURE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1934 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ED PIC +9(4)CR.
       PROCEDURE DIVISION.
           MOVE 12 TO WS-ED
           DISPLAY WS-ED
           STOP RUN.
