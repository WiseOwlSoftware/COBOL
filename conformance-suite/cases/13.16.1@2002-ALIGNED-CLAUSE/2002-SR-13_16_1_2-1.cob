      *>--- conformance-case
      *> id: 2002-SR-13_16_1_2-1
      *> rules: [2002-SR-13.16.1.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.1.2 SR1 (ALIGNED clause). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1942 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-GRP.
          05 W-A PIC X.
          05 W-B PIC X ALIGNED.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
