      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-p2
      *> rules: [2002-SR-13.16.38.5-p2, 2014-SR-13.18.40.5-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.5 p2 (PICTURE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1935 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9Z9.
       PROCEDURE DIVISION.
           MOVE 5 TO X
           DISPLAY X
           STOP RUN.
