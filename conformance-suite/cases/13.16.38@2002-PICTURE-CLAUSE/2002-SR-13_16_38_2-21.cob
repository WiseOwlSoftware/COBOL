      *>--- conformance-case
      *> id: 2002-SR-13_16_38_2-21
      *> rules: [2002-SR-13.16.38.2-21, 2014-SR-13.18.40.2-22,
      *>    2014-SR-13.18.40.5-p5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR21 (PICTURE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1935 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGNTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ED PIC 99+99.
       PROCEDURE DIVISION.
           MOVE 12 TO WS-ED
           DISPLAY WS-ED
           STOP RUN.
