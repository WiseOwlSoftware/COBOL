      *>--- conformance-case
      *> id: 2002-SR-13_16_38_2-23
      *> rules: [2002-SR-13.16.38.2-23, 2014-SR-13.18.40.2-24,
      *>    2014-SR-13.18.40.5-p3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR23 (PICTURE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1935 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICCUR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-AMT PIC 9$99.
       PROCEDURE DIVISION.
           MOVE 5 TO WS-AMT
           DISPLAY WS-AMT
           STOP RUN.
