      *>--- conformance-case
      *> id: 2002-SR-13_16_38_2-17
      *> rules: [2002-SR-13.16.38.2-17, 2014-SR-13.18.40.2-18,
      *>    2014-SR-13.18.40.2-25]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR17 (PICTURE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1934 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZSTAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC Z*9.
       PROCEDURE DIVISION.
           MOVE 5 TO WS-A.
           DISPLAY WS-A.
           STOP RUN.
