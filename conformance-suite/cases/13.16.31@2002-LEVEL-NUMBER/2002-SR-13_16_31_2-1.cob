      *>--- conformance-case
      *> id: 2002-SR-13_16_31_2-1
      *> rules: [2002-SR-13.16.31.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.31.2 SR1 (Level-number). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0001 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X VALUE "A".
       WS-B PIC X VALUE "B".
       PROCEDURE DIVISION.
           DISPLAY WS-A.
           STOP RUN.
