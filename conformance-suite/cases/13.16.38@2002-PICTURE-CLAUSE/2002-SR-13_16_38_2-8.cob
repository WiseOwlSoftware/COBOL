      *>--- conformance-case
      *> id: 2002-SR-13_16_38_2-8
      *> rules: [2002-SR-13.16.38.2-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR8 (PICTURE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2419 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9,9,, USAGE DISPLAY.
       PROCEDURE DIVISION.
           MOVE 12 TO X
           DISPLAY X
           STOP RUN.
